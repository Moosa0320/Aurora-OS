#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dir="$HOME/aurora-iso"
{ sleep 26; echo "screendump $dir/boot.ppm"; sleep 24; echo "screendump $dir/login.ppm"; echo "sendkey ret"; sleep 12; echo "screendump $dir/session.ppm"; sleep 2; echo quit; } | qemu-system-x86_64 -machine pc -m 1536 -vga std -nic none -boot d -cdrom Aurora-OS.iso -display none -monitor stdio -serial file:"$dir/serial.log" -no-reboot >/dev/null
cat "$dir/serial.log" | tail -20
cp "$dir/"*.ppm build/

