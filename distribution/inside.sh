#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/root.sh"
mount -t proc proc root/proc
mount -t sysfs -o ro sysfs root/sys
mount --bind /dev root/dev
mount -t tmpfs tmpfs root/run
mount -t tmpfs tmpfs root/tmp
chroot root /usr/bin/env -i HOME=/tmp PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C.UTF-8 /bin/bash -se <<'CHROOT'
set -eo pipefail
cd /tmp
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_QUICK_CONTROLS_STYLE=Fusion PULSE_SERVER=unix:/nonexistent AURORA_SESSION=1
mkdir -p /tmp/guest
chown 65534:65534 /tmp/guest
cd /tmp/guest
export XDG_RUNTIME_DIR=/tmp/guest
chmod 700 /tmp/guest
setpriv --reuid=nobody --regid=nogroup --clear-groups env HOME=/tmp/guest aurora --check
setpriv --reuid=nobody --regid=nogroup --clear-groups env HOME=/tmp/guest aurora --services
for app in nm-connection-editor qterminal lxqt-config-monitor lxqt-leave pcmanfm-qt pavucontrol-qt calamares-install-debian; do command -v "$app"; done
plymouth-set-default-theme aurora
ver=$(basename /lib/modules/*)
if test -e "/boot/initrd.img-$ver"; then
    update-initramfs -u -k "$ver"
else
    update-initramfs -c -k "$ver"
fi
lsinitramfs "/boot/initrd.img-$ver" > /tmp/contents
grep -E 'scripts/live$|aurora.script|signature.png' /tmp/contents
grep -q 'scripts/live$' /tmp/contents
grep -q 'aurora.script' /tmp/contents
CHROOT
