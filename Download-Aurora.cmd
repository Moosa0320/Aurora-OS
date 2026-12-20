@echo off
setlocal
cd /d "%~dp0" || exit /b 1
where gh.exe >nul 2>&1 || (
 echo Install GitHub CLI and run gh auth login first.
 goto fail
)
gh repo view Moosa0320/Aurora-OS --json visibility || goto fail
if not exist "Polaris-download" mkdir "Polaris-download" || goto fail
cd Polaris-download || goto fail
echo Downloading the installer parts and VM kit. Existing files will be skipped.
gh release download v1.0.0 -R Moosa0320/Aurora-OS -p "Aurora-Polaris-1.0-amd64.iso.???" -p "Aurora-Polaris-VM-Kit.zip" -p "Join-Aurora-ISO.cmd" --skip-existing || goto fail
echo Open Polaris-download and run Join-Aurora-ISO.cmd, then extract the VM kit beside the ISO.
pause
exit /b 0
:fail
echo Check your connection, GitHub access and free disk space, then retry.
pause
exit /b 1
