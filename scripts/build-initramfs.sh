#!/usr/bin/env bash
set -e

PROJECT_DIR="$HOME/tp-arm64-busybox"
cd "$PROJECT_DIR/rootfs"
find . -print0 | cpio --null -ov --format=newc | gzip -9 > "$PROJECT_DIR/output/initramfs.cpio.gz"
echo "initramfs generated: $PROJECT_DIR/output/initramfs.cpio.gz"
