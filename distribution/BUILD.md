# Rebuilding Aurora OS 1.0 Polaris

Use two disposable x86-64 environments, one with Qt 6.4 for compilation and a separate Ubuntu 24.04 build environment with Linux mount support. Allocate at least 30 GiB free on a reliable drive. Use the same project path for both. Never run these scripts on a production server. They mount the live filesystem and run Debian package scripts as root inside a chroot.

## Desktop

Install the prerequisites listed in install-ubuntu.sh. The following commands build the desktop and exercise both standalone and installed modes.

```sh
mkdir -p build
cmake -S . -B build/qt
cmake --build build/qt -j2
ctest --test-dir build/qt --output-on-failure
cp build/qt/nova build/aurora
node tests.cjs
```

The Qt artwork is already included. The optional --branding flag exports the signature and background in the current directory. The BIOS assets can be generated separately with distribution/export_art.py and PySide6.

## ISO

The input is Debian Live 13.8.0 LXQt amd64, obtained from the Debian CD image archive. Place it at build/debian.iso. prepare.sh checks the expected SHA-256 before extraction. Use a clean /work/polaris workspace. Run from the project root as root in the disposable builder.

```sh
apt-get update
apt-get install squashfs-tools xorriso rsync dosfstools mtools initramfs-tools-core zstd syslinux-common python3
mkdir -p /work/polaris
touch /work/polaris/use-overlay
unshare --mount --propagation private bash distribution/prepare.sh
unshare --mount --propagation private bash distribution/packages.sh private
unshare --mount --propagation private bash distribution/configure.sh
unshare --mount --propagation private bash distribution/remaster.sh
sha256sum -c Aurora-Polaris-1.0-amd64.sha256
```

The build scripts use live Debian repositories. Later package versions and timestamps can change the result. The final command validates the newly built output against its own manifest. Existing output files are protected from replacement. Configuration preserves Debian package identifiers, sets the desktop to start in LXQt, customizes the installer and Plymouth theme and rebuilds the initramfs. xorriso replays the original BIOS and UEFI boot records.

## Third-party software

This educational remix includes Debian packages, Qt, the Linux kernel, Calamares, GRUB and other upstream software. Package notices are in /usr/share/doc on the image. The project source archive contains the original Aurora work and build scripts, not a complete upstream source mirror. Review the licenses and corresponding source obligations before distributing the ISO externally.
