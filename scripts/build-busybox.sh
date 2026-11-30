#!/usr/bin/env bash
set -e

PROJECT_DIR="/root/tp-arm64-busybox"
BUSYBOX_VERSION="1.36.1"
SRC_DIR="/src/busybox-"
ROOTFS_DIR="/rootfs"

source "/scripts/env.sh"

cd ""
make distclean
make defconfig

sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y' .config
sed -i 's/CONFIG_TC=y/# CONFIG_TC is not set/' .config

make CC="" -j"4"
make CC="" CONFIG_PREFIX="" install

mkdir -p ""/{proc,sys,dev,etc,tmp,root,var/www,usr/share/udhcpc}
chmod 1777 "/tmp"

echo "Static BusyBox & root tree ready in: "
