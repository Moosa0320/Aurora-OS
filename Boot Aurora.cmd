@echo off
cd /d "%~dp0"
echo Booting the Aurora live ISO in an isolated VM. Files in the VM disappear at shutdown.
echo Press Ctrl+Alt+G to release the mouse. Initial Linux startup may take a minute.
wsl.exe -d NovaOS-Dev -u nova -- qemu-system-x86_64 -name "Aurora OS" -machine pc -m 1536 -vga std -nic none -boot d -cdrom Aurora-OS.iso -display gtk,zoom-to-fit=on -no-reboot
if errorlevel 1 pause
