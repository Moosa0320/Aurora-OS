#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
base=$project/build/debian.iso
work=/work/polaris
mkdir -p "$work"
cd "$work"
echo "eb904ae3b9a823e2d21a89a92989096bcb0e7803bb0218690d823a695595fe44  $base" | sha256sum -c
if [ ! -e extracted ]; then
    xorriso -osirrox on -indev "$base" -extract /live/filesystem.squashfs base.squashfs -extract /md5sum.txt base.md5 -extract /sha256sum.txt base.sha256 -extract /isolinux bios -extract /boot/grub grub
    touch extracted
fi
if [ -e use-overlay ]; then
    source "$project/distribution/root.sh"
    touch unpacked
elif [ ! -e unpacked ]; then
    unsquashfs -processors 3 -no-progress -d root base.squashfs
    touch unpacked
fi
ls -l root/etc/{resolv.conf,apt/sources.list*,sddm*} root/usr/share/sddm/themes || true
cat root/etc/calamares/modules/users.conf
df -h /work
