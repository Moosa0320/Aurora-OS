#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
project=$PWD
src=$PWD/distribution
source "$project/distribution/root.sh"
test -e dependencies
root=$PWD/root
test -e "$root/etc/debian_version"
# Slow virtual SATA storage can exceed the 30-second kernel default.
install -d "$root/etc/udev/rules.d"
cat > "$root/etc/udev/rules.d/99-aurora-virtual-disk.rules" <<'RULE'
ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd[a-z]", ATTRS{model}=="VBOX HARDDISK*", TEST=="device/timeout", ATTR{device/timeout}="180"
RULE
install -Dm755 "$project/build/aurora" "$root/usr/local/bin/aurora"
install -Dm755 "$src/aurora-session" "$root/usr/local/bin/aurora-session"
install -Dm644 "$src/aurora.desktop" "$root/etc/xdg/autostart/aurora.desktop"
install -Dm644 "$src/aurora.desktop" "$root/usr/share/applications/aurora.desktop"
install -Dm644 "$src/mark.png" "$root/usr/share/pixmaps/aurora.png"
install -Dm644 "$src/sky.png" "$root/usr/share/backgrounds/aurora.png"
install -Dm644 "$src/sky.png" "$root/boot/grub/aurora.png"
install -Dm644 "$src/bios.png" "$root/usr/share/backgrounds/polaris.png"
install -Dm644 "$project/startup.png" "$root/usr/share/backgrounds/credits.png"
for asset in aurora.plymouth aurora.script signature.png; do
    install -Dm644 "$src/$asset" "$root/usr/share/plymouth/themes/aurora/$asset"
done
install -d "$root/etc/default/grub.d"
cat > "$root/etc/default/grub.d/99-aurora.cfg" <<'GRUB'
GRUB_DISTRIBUTOR="Aurora OS 1.0"
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=5
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_BACKGROUND="/boot/grub/aurora.png"
GRUB
# Preserve Debian identifiers, codename and package sources for APT.
sed -i -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Aurora OS 1.0 Polaris (Debian 13)"/' -e 's/^NAME=.*/NAME="Aurora OS"/' "$root/usr/lib/os-release"
brand="$root/etc/calamares/branding/aurora"
install -d "$brand"
install -m644 "$src"/{branding.desc,show.qml,mark.png} "$brand/"
install -m644 "$project/startup.png" "$brand/welcome.png"
sed -i 's/^branding:.*/branding: aurora/;s/^prompt-install:.*/prompt-install: true/;s/^disable-cancel-during-exec:.*/disable-cancel-during-exec: true/' "$root/etc/calamares/settings.conf"
users="$root/etc/calamares/modules/users.conf"
sed -i '/^doAutoLogin:/d;s/minLength: -1/minLength: 8/' "$users"
printf '\ndoAutoLogin: false\n' >> "$users"
sed -i '/^Name\[/d;s/^Name=.*/Name=Install Aurora OS 1.0/;s/^Icon=.*/Icon=aurora/' "$root/usr/share/applications/calamares-install-debian.desktop"
# Retain the distribution-provided greeter and authentication stack.
for theme in "$root"/usr/share/sddm/themes/*elarun*; do
    if [ -f "$theme/theme.conf" ]; then
        printf '[General]\nbackground=/usr/share/backgrounds/aurora.png\n' > "$theme/theme.conf.user"
    fi
done
unshare --mount --propagation private bash "$src/inside.sh"
touch configured
