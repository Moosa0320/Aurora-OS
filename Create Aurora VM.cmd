@echo off
setlocal
cd /d "%~dp0"
set "VB=%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe"
set "VM=Aurora OS 1.0 Polaris"
set "ISO=%CD%\Aurora-Polaris-1.0-amd64.iso"
set "DISK=%CD%\Virtual Machines\%VM%\Aurora.vdi"
if not exist "%VB%" (
    echo Install VirtualBox or attach the ISO manually.
    goto stop
)
if not exist "%ISO%" (
    echo Extract this launcher beside Aurora-Polaris-1.0-amd64.iso.
    goto stop
)
"%VB%" showvminfo "%VM%" >nul 2>&1
if not errorlevel 1 (
    echo A VM with this name already exists. Open it in VirtualBox.
    goto stop
)
if exist "%CD%\Virtual Machines\%VM%" (
    echo The VM directory already exists. No files have been changed.
    goto stop
)
echo This creates a new VirtualBox VM with a blank 32 GiB dynamic disk here:
echo "%DISK%"
echo Existing disks are not attached. No operating system is installed automatically.
choice /M "Create and boot the new VM"
if errorlevel 2 exit /b 0
"%VB%" createvm --name "%VM%" --ostype Debian_64 --basefolder "%CD%\Virtual Machines" --register || goto fail
"%VB%" modifyvm "%VM%" --memory 3072 --cpus 1 --vram 128 --graphicscontroller vboxsvga --firmware bios --boot1 disk --boot2 dvd --boot3 none --boot4 none --nic1 nat --mouse usbtablet --usb-xhci on --audio-enabled on --audio-controller hda || goto fail
"%VB%" createmedium disk --filename "%DISK%" --size 32768 --format VDI || goto fail
"%VB%" storagectl "%VM%" --name SATA --add sata --controller IntelAhci --hostiocache on || goto fail
"%VB%" storageattach "%VM%" --storagectl SATA --port 0 --device 0 --type hdd --medium "%DISK%" || goto fail
"%VB%" storageattach "%VM%" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "%ISO%" || goto fail
"%VB%" startvm "%VM%" --type gui || goto fail
exit /b 0
:fail
echo VirtualBox stopped during setup. Inspect the VM in VirtualBox before retrying.
:stop
pause
exit /b 1
