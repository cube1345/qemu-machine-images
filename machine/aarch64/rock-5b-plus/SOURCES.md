# ROCK 5B+ sources and image contract

The image is built from pinned source revisions with the repository's shared
Buildroot container. It does not consume a QEMU release asset or a prebuilt
Radxa desktop image.

| Component | Source and revision |
| --- | --- |
| Buildroot | Upstream buildroot/buildroot, commit 313414b92c2501a2bc123ffa1b6383dca464de05 |
| Linux | rockchip-linux/kernel, commit 842bce76694b98a0ca80e4f8f2bb6afc5de463dd, Linux 6.1.43-15, archive SHA-256 00e9ca2f524a2eabaa65945f1245ad03d38f19a7c3a1ea25cc51f5510d2bd42c |
| Linux headers | Installed from the same pinned Linux source by Buildroot |
| Linux configuration | buildroot-external/board/linux.config, based on the Radxa RK3588 BSP configuration |
| U-Boot | Upstream U-Boot 2025.01, configured with rock5b-rk3588_defconfig and a QEMU SD/extlinux boot command |
| TF-A | Arm Trusted Firmware v2.12, RK3588 platform |
| Rockchip DDR firmware | Buildroot rockchip-rkbin package, RK3588 LPDDR4/LPDDR5 TPL blob selected in the defconfig |
| Test userspace | Buildroot BusyBox and glibc CPIO initramfs with the recipe's /init shell marker |

The direct Linux device tree is a small source file for the devices exercised
by this smoke test: one Cortex-A55 CPU, PSCI, the architectural timer, the
GICv3, and UART2. Its board model string is Radxa ROCK 5B+. The firmware
boot partition uses the same DTB so the two paths present the same Linux
hardware description.

The post-image hook creates a GPT SD image with the Rockchip firmware at LBA
64 and a FAT32 partition beginning at LBA 32768. It places Image, the
generated CPIO initramfs, and the device tree there with the matching
extlinux.conf. The release archive contains the three direct-boot files
and this firmware SD image under images/.
