#!/usr/bin/env bash
set -e

PROJECT_DIR="$HOME/tp-arm64-busybox"
KERNEL_VERSION="6.12.118"
SRC_DIR="$PROJECT_DIR/src/linux-$KERNEL_VERSION"

source "$PROJECT_DIR/scripts/env.sh"

mkdir -p "$PROJECT_DIR/output"
cd "$SRC_DIR"

make defconfig
make -j"$(nproc)" Image

cp arch/arm64/boot/Image "$PROJECT_DIR/output/Image"
echo "Succesfully compiled kernel: $PROJECT_DIR/output/Image"

+x ~/tp-arm64-busybox/scripts/build-kernel.sh
cat << 'EOF' > ~/tp-arm64-busybox/scripts/build-kernel.sh
#!/usr/bin/env bash
set -e

PROJECT_DIR="$HOME/tp-arm64-busybox"
KERNEL_VERSION="6.12.118"
SRC_DIR="$PROJECT_DIR/src/linux-$KERNEL_VERSION"

source "$PROJECT_DIR/scripts/env.sh"

mkdir -p "$PROJECT_DIR/output"
cd "$SRC_DIR"

make defconfig
make -j"$(nproc)" Image

cp arch/arm64/boot/Image "$PROJECT_DIR/output/Image"
echo "Succesfully compiled kernel: $PROJECT_DIR/output/Image"

