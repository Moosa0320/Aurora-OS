@echo off
cd /d "%~dp0"
wsl.exe -d NovaOS-Dev -u nova -- bash ./launch.sh
if errorlevel 1 pause
