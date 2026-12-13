#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/root.sh"
test -e unpacked
root=$PWD/root
# Use a private mount namespace to avoid sharing build-time mounts with WSL.
if [[ "${1:-}" != private ]]; then echo "Run through unshare --mount"; exit 1; fi
mount --make-rprivate /
mount -t proc proc "$root/proc"
mount -t sysfs -o ro sysfs "$root/sys"
mount --bind /dev "$root/dev"
mount -t devpts devpts "$root/dev/pts"
mount -t tmpfs tmpfs "$root/run"
mkdir -p "$root/run/systemd/resolve" "$root/run/resolvconf"
cp -L /etc/resolv.conf "$root/run/resolver"
if [ -L "$root/etc/resolv.conf" ]; then
    mv "$root/etc/resolv.conf" "$root/etc/resolv.conf.aurora-original"
    ln -s /run/resolver "$root/etc/resolv.conf"
    trap 'mv -Tf "$root/etc/resolv.conf.aurora-original" "$root/etc/resolv.conf"' EXIT
else
    mount --bind "$root/run/resolver" "$root/etc/resolv.conf"
fi
cat > "$root/run/trixie.list" <<EOF
deb https://deb.debian.org/debian trixie main
EOF
chroot "$root" /usr/bin/env -i HOME=/root PATH=/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive LC_ALL=C.UTF-8 /bin/bash -se <<'CHROOT'
set -e
opts=(-o Dir::Etc::sourcelist=/run/trixie.list -o Dir::Etc::sourceparts=- -o Acquire::Languages=none -o Acquire::Retries=3)
apt-get "${opts[@]}" update
extra=(qml6-module-qt-labs-settings qml6-module-qtquick-dialogs qml6-module-qtmultimedia open-vm-tools-desktop network-manager-gnome pipewire-audio plymouth-themes)
apt-get "${opts[@]}" -s --no-install-recommends install "${extra[@]}" >/tmp/aurora-plan
cat /tmp/aurora-plan
if grep '^Remv ' /tmp/aurora-plan | grep -Ev '^Remv (pulseaudio|pulseaudio-module-bluetooth|pulseaudio-module-gsettings|pulseaudio-module-zeroconf|pulseaudio-module-jack) '; then
    echo "Review package removals before continuing";exit 3
fi
if ! test -e /usr/sbin/policy-rc.d; then
    printf '#!/bin/sh\nexit 101\n' >/usr/sbin/policy-rc.d
    chmod 755 /usr/sbin/policy-rc.d
    trap 'unlink /usr/sbin/policy-rc.d' EXIT
fi
apt-get "${opts[@]}" -y --no-install-recommends install "${extra[@]}"
apt-get clean
dpkg --audit
CHROOT
touch dependencies
