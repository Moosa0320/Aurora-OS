# Aurora OS live image

**Developers: Moosa, Fatima, Manahil**

Use **Boot Aurora.cmd** from the project directory with Aurora-OS.iso beside it. This boots the ISO through QEMU in the NovaOS-Dev WSL distribution. The emulated PC starts from BIOS, loads ISOLINUX, decompresses a Linux kernel and initial RAM filesystem, and runs /init. The init script mounts virtual filesystems and starts Qt on the framebuffer as an unprivileged user. Linux initialization precedes the three-second Aurora title.

Select Guest and press Enter. Double-click desktop icons or use the dock. Ctrl+Alt+G releases the mouse. Exit Aurora OS powers down the live guest. Restart desktop restarts the interface only.

The live system is a demonstration. It uses a temporary home directory in RAM and a minimal BusyBox shell. There is no persistent disk, network or audio device. Closing the VM discards your work. Use Aurora Desktop.cmd for a persistent workspace in Ubuntu. Neither launcher modifies the Windows boot configuration.

## Run on another Linux host

Install qemu-system-x86 and qemu-system-gui. With Aurora-OS.iso in the current directory, run

```sh
qemu-system-x86_64 -machine pc -m 1536 -vga std -nic none -boot d -cdrom Aurora-OS.iso -display gtk,zoom-to-fit=on -no-reboot
```

The image targets a legacy x86-64 BIOS virtual PC with standard VGA and PS/2 devices. It is not designed as a physical disk installer or for UEFI Secure Boot.

## Rebuild on Ubuntu 24.04 amd64

First build the application with bash launch.sh --check. Then install the extra packages and run the following from the project directory.

```sh
sudo apt-get install busybox-static isolinux syslinux-common xorriso qemu-system-x86 qemu-system-gui cpio zstd kmod
mkdir -p build
bash live/build.sh
bash live/test.sh
```

The build uses the kernel and matching mouse module from Ubuntu packages in ~/aurora-iso/kernel. A first build downloads them using apt. The local image uses Ubuntu Linux 6.8.0-155-generic. The build also copies Qt 6, the required runtime libraries, DejaVu fonts, BusyBox, setpriv and ISOLINUX. The source archive omits the binary ISO. Review upstream license, attribution and corresponding source requirements before redistributing the image.

The test boots a virtual PC, captures the framebuffer at intervals, and sends Return. Inspect build/login.ppm and build/session.ppm and the serial output in ~/aurora-iso/serial.log. Timing varies with host speed. The startup timing and app checks run separately via CTest.

