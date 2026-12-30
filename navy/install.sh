#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
src=$PWD
app="$HOME/.local/share/aurora-lx"
d="$HOME/.local/share/aurora-navy"
theme="$HOME/.local/share/lxqt/themes/AuroraNavy"
cfg="$HOME/.config/lxqt"
desk=$(xdg-user-dir DESKTOP)
menu="$HOME/.local/share/applications"
test -x ./aurora && test -x ./infer || { echo "Extract the release package first."; exit 1; }
test -n "$desk" && test "$desk" != "$HOME"
mkdir -p "$app" "$d" "$theme" "$cfg" "$desk" "$menu" "$HOME/.config/autostart"
backup=$(mktemp -d "$d/backup-XXXXXXXX")
for file in "$cfg"/{panel,lxqt}.conf "$HOME/.config/autostart/aurora.desktop"; do
    if test -f "$file"; then cp "$file" "$backup/"; fi
done
echo "Configuration backup in $backup"
for bin in aurora infer; do
    install -m755 "$bin" "$app/$bin.new"
    mv "$app/$bin.new" "$app/$bin"
done
install -m755 launch.sh "$app/launch"
install -m644 [0-9]*.png bar.svg "$d/"
cp -rL /usr/share/lxqt/themes/dark/. "$theme/"
sed "s|@ASSETS@|$d|g" panel.qss >> "$theme/lxqt-panel.qss"
sed 's@</svg>@<rect width="1920" height="1080" fill="#020e25" opacity="0.36"/></svg>@' /usr/share/lxqt/themes/debian/wallpaper.svg > "$d/blue.svg"
i=0
while read -r name; do
    f="aurora-lx-$i.desktop"
    cat > "$menu/$f" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Exec="$app/launch" $i
Icon=$d/$i.png
Terminal=false
Categories=Utility;
EOF
    install -m755 "$menu/$f" "$desk/$f"
    gio set "$desk/$f" metadata::trust true || true
    touch "$desk/$f"
    i=$((i+1))
done < names
cp "$menu/aurora-lx-13.desktop" "$HOME/.config/autostart/"
printf '[Desktop Entry]\nType=Application\nName=Aurora OS\nHidden=true\n' > "$HOME/.config/autostart/aurora.desktop"
cd "$cfg"
python3 "$src/panel.py"
if ! test -f lxqt.conf; then echo '[General]' > lxqt.conf; fi
sed -i '/^theme=/d; /^\[General\]/a theme=AuroraNavy' lxqt.conf
pcmanfm-qt --set-wallpaper="$d/blue.svg" --wallpaper-mode=zoom
xfconf-query -c xfwm4 -lv > "$backup/xfwm.txt"
xfconf-query -c xfwm4 -p /general/unredirect_overlays -n -t bool -s false
xfconf-query -c xfwm4 -p /general/vblank_mode -n -t string -s off
echo "Sign out and back in to load the new desktop."
