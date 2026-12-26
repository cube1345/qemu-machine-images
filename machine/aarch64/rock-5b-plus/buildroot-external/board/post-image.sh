#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

board_dir="$(dirname -- "${BASH_SOURCE[0]}")"
"${HOST_DIR}/bin/dtc" -I dts -O dtb -o "${BINARIES_DIR}/rock-5b-plus.dtb" \
    "${board_dir}/rock-5b-plus.dts"
