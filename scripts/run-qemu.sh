#!/usr/bin/env bash
PROJECT_DIR="/root/tp-arm64-busybox"

qemu-system-aarch64   -M virt  -cpu cortex-a53  -m 512M  -nographic  -kernel "/output/Image"  -initrd "/output/initramfs.cpio.gz"  -append "console=ttyAMA0 rdinit=/init"
