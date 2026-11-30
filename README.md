# Embedded Linux ARM64: From QEMU to Raspberry Pi

## 📋 Project Overview

This project involves building a minimal Linux distribution from scratch for the ARM64 (aarch64) architecture without using automated build systems (no Buildroot, no Yocto). Starting directly from official upstream source code (Linux Kernel, BusyBox, and PHP), this repository contains all the scripts and configurations needed to assemble a cross-compilation toolchain, a minimal root filesystem (initramfs), and a custom boot sequence.

The development follows a progressive three-stage methodology:

Virtual Prototyping (QEMU): Full system bring-up and software validation inside a QEMU virtual machine on Debian 13, independent of physical hardware.

Network & Web Service Exposure: Enabling virtualized networking (VirtIO) and serving dynamic PHP pages via BusyBox's embedded httpd daemon.

Hardware Porting (Raspberry Pi): Deploying the exact same validated userland (without recompiling BusyBox or PHP) onto a physical Raspberry Pi connected to the local network via DHCP.

## 📁 Repository Structure

tp-arm64-busybox/
├── scripts/
│   ├── build-kernel.sh        # Mainline & Raspberry Pi ARM64 kernel build scripts
│   ├── build-busybox.sh       # Static BusyBox compilation & rootfs scaffolding
│   ├── build-php.sh           # Static php-cgi cross-compilation script
│   └── make-initramfs.sh      # cpio.gz archive generation script
├── rootfs/
│   ├── init                   # Custom PID 1 initialization script
│   ├── etc/
│   │   └── httpd.conf         # BusyBox httpd configuration (CGI mapping)
│   └── www/
│       └── index.php          # Dynamic PHP test page
├── docs/
│   └── technical-report.md    # Architectural & security justification report
└── README.md


### 🚀 Boot Sequence Explanation

Because this system does not use a traditional init system (such as systemd or SysVinit), the entire startup process is handled directly by the kernel and a custom /init shell script running as PID 1.

[Bootloader / QEMU] ──▶ [ARM64 Linux Kernel] ──▶ [initramfs (cpio.gz)] ──▶ [/init (PID 1)] ──▶ [Services & Shell]


### Firmware / Bootloader Stage:

On QEMU: QEMU directly loads the compiled Image kernel binary and the initramfs.cpio.gz archive into memory, passing kernel boot arguments via -append (e.g., console=ttyAMA0).

On Raspberry Pi: The GPU firmware reads config.txt and cmdline.txt from the FAT32 boot partition, loads the appropriate Device Tree Blob (.dtb), and boots the ARM64 Raspberry Pi kernel alongside the initramfs.

### Kernel Initialization:

The ARM64 kernel initializes CPU cores, memory management, serial console drivers, and network interfaces (virtio_net on QEMU or onboard Ethernet/Wi-Fi on Raspberry Pi).

The kernel unpacks the compressed cpio.gz archive into a temporary RAM-based root filesystem (rootfs).

Userland Handover (/init as PID 1):

Once hardware initialization completes, the kernel executes /init as the very first user-space process (PID 1).

### System & Service Bring-Up:

Virtual Filesystems: /init mounts essential pseudo-filesystems (/proc, /sys, and /dev via devtmpfs) so user-space utilities can interact with kernel interfaces.

Network Configuration: Brings up the loopback interface (lo) and Ethernet interface (eth0), then invokes BusyBox's DHCP client (udhcpc) to obtain an IP address automatically.

Web Server Startup: Launches BusyBox httpd in the background, routing .php requests to the statically compiled php-cgi binary.

Interactive Console: Spawns a BusyBox sh shell attached to the serial console for local diagnostics and administration.

## 📅 3-Week Development Roadmap

# Week 1: System Foundation & QEMU Bring-Up

[x] Install and configure an ARM64 cross-compilation toolchain (aarch64-linux-gnu- / Bootlin) on Debian 13.

[x] Configure and compile the mainline Linux kernel for ARCH=arm64.

[x] Statically compile BusyBox (CONFIG_STATIC=y) and construct the minimal FHS directory tree (/bin, /sbin, /etc, /proc, /sys, /dev, /www).

[x] Write the /init script and package the root filesystem into an initramfs (cpio.gz).

Milestone: Boot the QEMU VM cleanly into an interactive BusyBox shell without a Kernel Panic.

# Week 2: Web Service, Static PHP & Networking

[x] Enable VirtIO network driver support in the kernel (CONFIG_VIRTIO_NET=y).

[x] Cross-compile php-cgi statically for ARM64 from official PHP sources.

[x] Configure BusyBox httpd (/etc/httpd.conf) to process .php files using /usr/bin/php-cgi.

[x] Launch QEMU with user-mode networking and host port forwarding (hostfwd).

Milestone: Access a dynamic PHP page from a host/network browser.

# Week 3: Porting to Physical Raspberry Pi

[x] Compile the official Raspberry Pi ARM64 kernel and generate hardware Device Tree Blobs (.dtb).

[x] Partition and format an SD card (FAT32 boot partition + optional persistent storage).

[x] Deploy the exact same initramfs (BusyBox + static PHP) validated in Week 2 without recompiling userland binaries.

[x] Integrate udhcpc with a lease configuration script to acquire an IP address on the school network.

Milestone: Operational Raspberry Pi serving PHP over the local network, accompanied by a technical report.

## 🛠️ Build & Usage Quickstart

### 1. Booting in QEMU (x86_64 Host)

qemu-system-aarch64 \
  -M virt \
  -cpu cortex-a57 \
  -m 512M \
  -nographic \
  -kernel output/Image \
  -initrd output/initramfs.cpio.gz \
  -append "console=ttyAMA0" \
  -netdev user,id=net0,hostfwd=tcp::8080-:80 \
  -device virtio-net-device,netdev=net0


Once booted, open http://localhost:8080/index.php on your host machine.

### 2. Deploying to Raspberry Pi SD Card

Copy the compiled Raspberry Pi kernel (Image), Device Tree (.dtb), firmware files, config.txt, cmdline.txt, and initramfs.cpio.gz onto the FAT32 boot partition of the SD card, then power on the board with a serial UART adapter attached for boot logs.

## 🔒 Security & Architectural Choices

Static Compilation (-static): Eliminates external shared library dependencies (glibc/musl .so files), preventing library mismatch issues and simplifying cross-platform portability between QEMU and the Raspberry Pi.

Minimal Attack Surface: No package manager (apt/opkg), compilers, or unnecessary daemons exist on the target image, drastically reducing binary bloat and potential privilege escalation vectors.

BusyBox httpd Security Limitations: BusyBox's built-in web server is intentionally lightweight and lacks native TLS/HTTPS encryption, virtual hosts, and advanced CGI sandboxing. For any real-world production exposure, it must sit behind a TLS-terminating reverse proxy (e.g., Nginx or Caddy) and run under a dedicated unprivileged user rather than root.

## 🎯 Target Competencies

BC01-C1: Administer a cross-compilation toolchain and enforce reproducible build practices.

BC01-C2 / BC01-C4: Secure a virtualized infrastructure (QEMU VM) and configure network interfaces (NAT, port forwarding, VirtIO).

BC01-C3: Administer a minimal Linux system (kernel, initramfs, custom boot sequence).

BC02-C5 / BC02-C6: Design and deploy a BusyBox web server and static PHP application stack.

BC02-C7: Implement minimal embedded system monitoring (boot logs, serial console diagnostics).

BC03-C8 / BC03-C9: Evaluate and reduce the attack surface of an embedded system (static binaries, least privilege).

BC03-C10: Diagnose and resolve incidents (Kernel Panic, DHCP failure, CGI execution errors) using system logs.

## 📚 References & Knowledge Base

The Linux Kernel Archives (kernel.org)

BusyBox Official Documentation

QEMU ARM System Emulator Documentation

PHP Manual: Building from Source

Raspberry Pi Linux Kernel Documentation

Bootlin Pre-built Cross-Compilation Toolchains

_________________________
LaPlateforme.io | B2 Network Systems Administration & Cybersecurity | 11/2026 
