#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
source "$project/distribution/root.sh"
test -e configured
if [ -e root/etc/resolv.conf.aurora-original ]; then exit 1; fi
out="$project/Aurora-Polaris-1.0-amd64.iso"
test ! -e "$out" || { echo "Output exists. Move it before rebuilding."; exit 1; }
mkdir -p changes/{live,boot/grub,isolinux}
cp "$project/distribution/menu.cfg" changes/isolinux/menu.cfg
cp "$project/distribution/grub.cfg" changes/boot/grub/grub.cfg
cp "$project/distribution/sky.png" changes/boot/grub/aurora.png
cp "$project/distribution/bios.png" changes/isolinux/splash.png
sed 's/timeout 0/timeout 200/' bios/isolinux.cfg > changes/isolinux/isolinux.cfg
cp /usr/lib/syslinux/modules/bios/poweroff.c32 changes/isolinux/
chroot root dpkg-query -W > changes/live/filesystem.packages
kernel=$(basename root/boot/vmlinuz-*)
ver=${kernel#vmlinuz-}
cp root/boot/initrd.img-"$ver" changes/live/initrd.img
cp changes/live/initrd.img changes/live/initrd.img-"$ver"
mksquashfs root changes/live/filesystem.squashfs -noappend -comp zstd -Xcompression-level 5 -b 1M -processors 2 -mem 384M -no-progress
python3 "$project/distribution/manifest.py"
args=()
while read -r file; do args+=(-map "changes/$file" "/$file"); done < <(cd changes && find . -type f -printf '%P\n')
xorriso -indev "$project/build/debian.iso" -outdev "$out" -volid AURORA_1_0 -file_size_limit 8g -- -overwrite on "${args[@]}" -boot_image any replay -commit -end
xorriso -indev "$out" -report_el_torito plain
cd "$project"
sha256sum Aurora-Polaris-1.0-amd64.iso > Aurora-Polaris-1.0-amd64.sha256
