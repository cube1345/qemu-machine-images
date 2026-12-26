#!/usr/bin/env bash

set -euo pipefail

if (( $# != 1 )); then
    echo "usage: $0 IMAGES_DIR" >&2
    exit 2
fi

images="$(realpath -e -- "$1")"
work="$(mktemp -d --tmpdir="${images}" .rock-5b-plus.XXXXXX)"
trap 'rm -rf -- "${work}"' EXIT

linux_package="${images}/linux.deb"
uboot_package="${images}/uboot.deb"
kernel_package="${work}/linux"
uboot_package_dir="${work}/uboot"
rootfs="${work}/rootfs"
disk="${images}/rock-5b-plus-linux.raw"
partition="${work}/boot.ext4"
partition_start=32768
partition_sectors=196608
spl_lba=64
fit_lba=16384

for input in "${linux_package}" "${uboot_package}" \
    "${images}/rootfs.cpio.gz" "${images}/rock-5b-plus.dtb"; do
    [[ -s "${input}" ]] || {
        printf 'required image input is missing or empty: %s\n' "${input}" >&2
        exit 1
    }
done

mkdir -p -- "${kernel_package}" "${uboot_package_dir}" "${rootfs}"
dpkg-deb --extract "${linux_package}" "${kernel_package}"
dpkg-deb --extract "${uboot_package}" "${uboot_package_dir}"

kernel_gzip="${kernel_package}/boot/vmlinuz-6.1.43-15-rk2312"
uboot_board="${uboot_package_dir}/usr/lib/u-boot/rock-5b-plus"
[[ -s "${kernel_gzip}" ]] || {
    echo 'Radxa Linux package does not contain the expected kernel' >&2
    exit 1
}
[[ -s "${uboot_board}/idbloader.img" && -s "${uboot_board}/u-boot.itb" ]] || {
    echo 'Radxa U-Boot package does not contain ROCK 5B+ firmware' >&2
    exit 1
}

gzip -dc -- "${kernel_gzip}" > "${images}/Image"
mkdir -p -- "${rootfs}/boot/dtb/rockchip" "${rootfs}/boot/extlinux"
cp -- "${images}/Image" "${rootfs}/boot/Image"
cp -- "${images}/rootfs.cpio.gz" "${rootfs}/boot/initramfs.cpio.gz"
cp -- "${images}/rock-5b-plus.dtb" \
    "${rootfs}/boot/dtb/rockchip/rk3588-rock-5b-plus.dtb"
cat > "${rootfs}/boot/extlinux/extlinux.conf" <<'EOF'
default qemu
timeout 0
label qemu
    menu label Radxa ROCK 5B+ QEMU Linux
    linux /boot/Image
    initrd /boot/initramfs.cpio.gz
    fdt /boot/dtb/rockchip/rk3588-rock-5b-plus.dtb
    append console=ttyS2,1500000n8 earlycon clk_ignore_unused loglevel=7 rdinit=/init
EOF

truncate -s 128M "${disk}"
sgdisk --clear --disk-guid=5b358000-0000-4000-8000-000000000001 \
    --new="1:${partition_start}:$((partition_start + partition_sectors - 1))" \
    --partition-guid=1:5b358000-0000-4000-8000-000000000002 \
    --typecode=1:8300 --change-name=1:rootfs "${disk}"
truncate -s "$((partition_sectors * 512))" "${partition}"
mkfs.ext4 -q -F -L rootfs -d "${rootfs}" "${partition}"
dd if="${partition}" of="${disk}" bs=512 \
    seek="${partition_start}" conv=notrunc status=none
dd if="${uboot_board}/idbloader.img" of="${disk}" bs=512 \
    seek="${spl_lba}" conv=notrunc status=none
dd if="${uboot_board}/u-boot.itb" of="${disk}" bs=512 \
    seek="${fit_lba}" conv=notrunc status=none

rm -- "${linux_package}" "${uboot_package}"
