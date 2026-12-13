#!/bin/bash
# Source from a private mount namespace. Keep local edits across build phases.
set -eu
cd /work/polaris
if [ -f use-overlay ] && ! mountpoint -q root; then
    test -e extracted
    mkdir -p base edit scratch root
    mount -t squashfs -o ro,loop base.squashfs base
    mount -t overlay overlay -o "lowerdir=$PWD/base,upperdir=$PWD/edit,workdir=$PWD/scratch" root
fi
test -e root/etc/debian_version
