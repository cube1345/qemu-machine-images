# Radxa ROCK 5B+ QEMU image

This recipe builds a QEMU smoke image for the rock-5b-plus machine. The
archive contains the Linux kernel and initramfs for direct boot, plus a raw
SD image that starts the same guest through Rockchip firmware and U-Boot.
Both modes use a one-CPU, 1 GiB QEMU configuration and the UART2 console.

The firmware image places Buildroot's Rockchip SPL/U-Boot image at LBA 64.
Its GPT boot partition contains the kernel, initramfs, the QEMU-compatible
ROCK 5B+ device tree, and an extlinux.conf entry. U-Boot scans that
partition and starts Linux. The root filesystem used by the smoke test is
the generated initramfs, so the image does not need a writable root partition.

Build the component with the repository's standard Docker Bake workflow:

~~~console
docker buildx bake \
  --file scripts/docker-bake.hcl \
  --file machine/aarch64/rock-5b-plus/build.hcl \
  release-components
scripts/assemble-machine-images.sh components output
~~~

Launch the default direct boot or select firmware boot explicitly:

~~~console
QEMU_EXECUTABLE=/absolute/path/to/qemu-system-aarch64 \
  ./machine/aarch64/rock-5b-plus/run.sh

QEMU_EXECUTABLE=/absolute/path/to/qemu-system-aarch64 \
  ./machine/aarch64/rock-5b-plus/run.sh firmware
~~~

The machine recipe requires the QEMU rock-5b-plus model with its downstream
firmware boot support. It does not model Radxa's NPU runtime or desktop image.
