# Aurora OS 1.0 Polaris

**Moosa, Fatima and Manahil · Installation guide for x86-64 virtual machines**

Start with the [release download and ISO assembly steps](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.0.0).

Use **Aurora-Polaris-1.0-amd64.iso** for a new installation. The older Aurora-OS.iso demo and its Boot Aurora.cmd launcher run entirely in memory. Keep the two images separate.

## 1. Choose your virtual machine

Use a new VM with one empty 32 GiB virtual disk, one or two CPU cores and 3–4 GiB of RAM. Choose BIOS or UEFI before installation and keep the same firmware afterwards. Use a standard PC with Secure Boot disabled for this custom build. NAT provides outbound connectivity when available. The installer uses local files from the ISO.

**VirtualBox on Windows.** Place Create Aurora VM.cmd beside the ISO in a writable directory and double-click it. Confirm creation only when the displayed path is suitable. It creates a dynamically allocated VDI in a Virtual Machines subfolder and starts the VM. For manual setup, choose Linux / Debian 64-bit, skip unattended installation, select VBoxSVGA with 128 MB and 3D acceleration off, enable host I/O caching on the SATA controller, attach an empty SATA disk and mount the ISO as a virtual DVD.

**VMware Workstation.** Extract Aurora-Polaris.vmx and Aurora-Blank.vmdk into a fresh folder alongside the ISO. Open the VMX and power on. The disk starts empty and grows with use. Keep a clean copy of the template and never extract a blank disk over a working installation. For manual setup choose a Debian 64-bit VM, select manual installation, add the ISO as a connected virtual CD/DVD and create a new virtual hard drive. Use the existing configuration only in VMware, not as a shared disk between running VMs.

Store the ISO on NTFS, exFAT or another filesystem that supports files larger than 4 GiB. Verify it in PowerShell using `Get-FileHash .\Aurora-Polaris-1.0-amd64.iso` and compare with the companion .sha256 file.

## 2. Install

1. Choose **Install Aurora OS 1.0** in the boot menu. Alternatively, select Try and use the install button. The live session is temporary.
2. Select language, timezone and keyboard. Confirm your keyboard layout before choosing a password.
3. Review the device model and capacity. **Erase disk deletes the entire selected disk.** Use it only for the new, empty virtual disk. Stop if you see a host disk or a disk containing work. Use the automatic ext4 layout for an ordinary test installation.
4. Enter your name, login name, computer name and a unique password. Leave automatic login disabled. The first account can run administrative commands through sudo.
5. Review the summary and confirm installation. Wait until the installer reports success.
6. Power off or restart as prompted. Disconnect the ISO from the virtual optical drive. Keep the virtual disk attached. If the installation menu reappears, eject the virtual DVD and boot from the disk.

## 3. Verify login and storage

Use the Linux account created in step 4 at the graphical sign-in screen. Aurora runs in your LXQt session. Use the account menu for the Linux terminal, file manager, system controls or underlying LXQt desktop. Reopen Aurora from the application menu if you close it.

Create a file named hello.txt in Aurora Editor. In the Linux terminal, verify the username, disk and file.

```sh
whoami
findmnt /
ls -l ~/Aurora/hello.txt
```

Restart with the ISO disconnected and sign in again. Open the same file. A root filesystem backed by the virtual disk and a surviving file demonstrate persistence. The live environment normally shows an overlay filesystem.

## 4. System services

- **Display** opens LXQt monitor settings. For a small guest screen try 1280 × 800 or larger.
- **Sound** opens volume controls. Ensure that the VM's virtual audio adapter is enabled and its host output is available.
- **Network** edits NetworkManager connections. Check that the virtual network cable is connected and use NAT for a typical laptop.
- **Packages** are managed by Debian APT. After installation and with a working network, run `sudo apt update` and use `sudo apt install` with a package name.
- **Authentication** is provided by the operating system's display manager and PAM. Changing your password with `passwd` affects the Linux account.
- **Restart desktop** restarts the Aurora interface. **Reboot** restarts the guest OS. Shut down the guest before copying or moving its disk.

## 5. Troubleshooting

If the normal graphics mode fails, try Basic graphics and disable accelerated 3D in the VM. If login returns to the greeter, select the LXQt session. If the installer reports insufficient space, use a fresh larger virtual disk. If your files disappear after restart, check whether you started the live ISO again or reverted a snapshot. Do not reinstall over a disk containing files you want to recover.

## 6. Validation on 13 December 2026

VirtualBox 7.2.14 completed an offline BIOS installation on a new 32 GiB SATA disk with 2816 MiB RAM. The guest booted from /dev/sda1 (ext4) with an empty optical drive. After two password logins separated by a restart, the boot ID changed and ~/Aurora/persistence.txt still contained Polaris-verified-9071. The package audit returned no issues. NetworkManager and PipeWire were active.

VMware and UEFI boot remain untested. The network cable was disconnected during validation. Internet access and audio output still need testing.
