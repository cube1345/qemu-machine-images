#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

board_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export PATH="${HOST_DIR}/bin:${PATH}"
images="${BINARIES_DIR}"
disk="${images}/rock-5b-plus-linux.raw"
partition_start=32768
partition_sectors=196608

dtc -I dts -O dtb -o "${images}/rock-5b-plus.dtb" \
    "${board_dir}/rock-5b-plus.dts"

test -s "${images}/Image"
test -s "${images}/rootfs.cpio.gz"
test -s "${images}/u-boot-rockchip-spi.bin"
firmware_size="$(stat --format='%s' "${images}/u-boot-rockchip-spi.bin")"
(( firmware_size <= (partition_start - 64) * 512 )) || {
    echo 'Rockchip firmware overlaps the GPT boot partition' >&2
    exit 1
}

truncate -s 128M "${disk}"
sgdisk --clear --disk-guid=5b358000-0000-4000-8000-000000000001 \
    --new="1:${partition_start}:$((partition_start + partition_sectors - 1))" \
    --partition-guid=1:5b358000-0000-4000-8000-000000000002 \
    --typecode=1:0700 --change-name=1:boot "${disk}"
mkfs.vfat -F 32 -i 5b358001 --offset="${partition_start}" "${disk}" 98304
dd if="${images}/u-boot-rockchip-spi.bin" of="${disk}" \
    bs=512 seek=64 conv=notrunc status=none

fat="${disk}@@$((partition_start * 512))"
mmd -i "${fat}" ::/boot
mmd -i "${fat}" ::/boot/dtb
mmd -i "${fat}" ::/boot/dtb/rockchip
mmd -i "${fat}" ::/boot/extlinux
mcopy -i "${fat}" "${images}/Image" ::/boot/Image
mcopy -i "${fat}" "${images}/rootfs.cpio.gz" ::/boot/initramfs.cpio.gz
mcopy -i "${fat}" "${images}/rock-5b-plus.dtb" \
    ::/boot/dtb/rockchip/rk3588-rock-5b-plus.dtb
cat > "${BUILD_DIR}/extlinux.conf" <<'EOF'
default qemu
timeout 0
label qemu
    menu label Radxa ROCK 5B+ QEMU Linux
    linux /boot/Image
    initrd /boot/initramfs.cpio.gz
    fdt /boot/dtb/rockchip/rk3588-rock-5b-plus.dtb
    append console=ttyS2,1500000n8 earlycon clk_ignore_unused loglevel=7 rdinit=/init
EOF
mcopy -i "${fat}" "${BUILD_DIR}/extlinux.conf" ::/boot/extlinux/extlinux.conf
