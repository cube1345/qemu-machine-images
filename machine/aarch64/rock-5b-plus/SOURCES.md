# ROCK 5B+ sources and image contract

The release uses the pinned Buildroot source with the Bootlin AArch64 glibc
stable external toolchain. Buildroot produces the BusyBox CPIO initramfs and
the QEMU-compatible ROCK 5B+ device tree. The Radxa kernel and U-Boot
packages are fetched as separately pinned blobs and checked by SHA-256.

| Component | Source and revision |
| --- | --- |
| Buildroot | Upstream buildroot/buildroot, commit 313414b92c2501a2bc123ffa1b6383dca464de05 |
| Toolchain | Bootlin AArch64 glibc stable toolchain |
| Linux package | [Radxa linux-rk2312 6.1.43-15 release](https://github.com/radxa-pkg/linux-rk2312/releases/download/6.1.43-15/linux-image-6.1.43-15-rk2312_6.1.43-15-3176a44da_arm64.deb), SHA-256 `9d1bc0343a89fc39e44bf1c3f27177ffe60e6f3414ae88ede70332fdf786f86f` |
| U-Boot package | [Radxa u-boot-rknext 2017.09-33 release](https://github.com/radxa-pkg/u-boot-rknext/releases/download/2017.09-33/u-boot-rknext_2017.09-33-f73b1ee_arm64.deb), SHA-256 `2545d3f41f5008010bc88e58f2edbfde52023de999250aadfcca07b7adda1743` |
| Kernel Image | Gzip-compressed `/boot/vmlinuz-6.1.43-15-rk2312` from the Radxa Linux package, expanded to `Image`; SHA-256 `356a9085a1bc5144aeb19c7eb0bb21ab446ad26d24074e55be0b5c901b64510a` |
| Rockchip boot firmware | `rock-5b-plus/idbloader.img` and `rock-5b-plus/u-boot.itb` from the Radxa U-Boot package |

The firmware SD image is 128 MiB. Its GPT ext4 partition starts at LBA 32768
and contains `/boot/Image`, `/boot/initramfs.cpio.gz`, the generated board
DTB, and `/boot/extlinux/extlinux.conf`. The SPL is written at LBA 64 and
the FIT U-Boot image at LBA 16384. The extlinux entries retain the paths
used by the previous firmware image. The initramfs comes from Buildroot and
starts the smoke-test shell through `/init`.

The direct-boot release files are `Image`, `rock-5b-plus.dtb`, and
`rootfs.cpio.gz`. The firmware release file is `rock-5b-plus-linux.raw`.
