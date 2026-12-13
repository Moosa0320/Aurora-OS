#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
project="$PWD"
work="$HOME/aurora-iso"
mkdir -p "$work"
cd "$work"
if ! compgen -G 'kernel/boot/vmlinuz-*' >/dev/null; then
    image=$(apt-cache depends linux-image-virtual | awk '/Depends: linux-image-[0-9]/{print $2;exit}')
    test -n "$image"
    apt-get download "$image" "${image/image/modules}"
    for deb in *.deb; do dpkg-deb -x "$deb" kernel; done
fi
mkdir -p disc/isolinux
cp /usr/lib/ISOLINUX/isolinux.bin /usr/lib/syslinux/modules/bios/ldlinux.c32 disc/isolinux/
cp kernel/boot/vmlinuz-* disc/linux
cat > disc/isolinux/isolinux.cfg <<'CFG'
DEFAULT aurora
PROMPT 0
TIMEOUT 1
LABEL aurora
    KERNEL /linux
    APPEND initrd=/aurora.zst vga=0x31a console=ttyS0,115200 quiet loglevel=3 vt.global_cursor_default=0
CFG
root=$(mktemp -d "$work/stage.XXXXXX")
chmod 755 "$root"
mkdir -p "$root"/{dev,proc,sys,tmp,home/aurora,run,bin,etc,lib,lib64,usr/bin}
cp /bin/busybox "$root/bin"
cp /usr/bin/setpriv "$root/usr/bin"
cp "${1:-$HOME/nova-build/nova}" "$root/usr/bin/aurora"
cp "$project/live/init" "$root/init"
chmod +x "$root/init"
ln -s busybox "$root/bin/sh"
zstd -dc kernel/lib/modules/*/kernel/drivers/input/mouse/psmouse.ko.zst > "$root/psmouse.ko"
printf 'root:x:0:0:root:/root:/bin/sh\naurora:x:1000:1000:Aurora:/home/aurora:/bin/sh\n' > "$root/etc/passwd"
printf 'root:x:0:\naurora:x:1000:\n' > "$root/etc/group"
qt=/usr/lib/x86_64-linux-gnu/qt6
mkdir -p "$root$qt/plugins/platforms"
cp -r "$qt/qml" "$root$qt/"
cp "$qt/plugins/platforms/libqlinuxfb.so" "$root$qt/plugins/platforms/"
cp -r "$qt/plugins"/{imageformats,multimedia,generic} "$root$qt/plugins/"
mkdir -p "$root/usr/share/fonts"
cp /usr/share/fonts/truetype/dejavu/DejaVuSans{,-Bold,Mono}.ttf "$root/usr/share/fonts/"
echo '<fontconfig><dir>/usr/share/fonts</dir><cachedir>/tmp/fonts</cachedir></fontconfig>' > "$root/etc/fonts.conf"
{
    ldd "$root/usr/bin/aurora" "$root/usr/bin/setpriv"
    find "$root$qt" -name '*.so' -exec ldd {} +
} | awk '/=> \//{print $3} /^\s*\/lib64/{print $1}' | sort -u > libs
while read -r lib; do cp -L --parents "$lib" "$root"; done < libs
cp -L /lib64/ld-linux-x86-64.so.2 "$root/lib64/"
(cd "$root"; find . -print0 | cpio --null -o -H newc --owner=0:0 | zstd -T2 -3 > "$work/disc/aurora.zst")
xorriso -as mkisofs -V AURORA_OS -o "$project/Aurora-OS.iso" -b isolinux/isolinux.bin -c isolinux/boot.cat -no-emul-boot -boot-load-size 4 -boot-info-table disc
echo "$root" > last-stage

