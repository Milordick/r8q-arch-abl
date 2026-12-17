#!/usr/bin/env bash
# Build and AVB-sign the ABL-safe recovery boot image.
# Usage: scripts/build-bootimg.sh [Image] [dtb] [output.img]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="${BUILD_DIR:-$ROOT/build}"
IMAGE="${1:-$BUILD/kernel-out/Image}"
DTB="${2:-$BUILD/kernel-out/sm8250-samsung-r8q.dtb}"
OUT="${3:-$BUILD/recovery.img}"
KEY="${AVB_KEY:-$ROOT/keys/avb-rsa4096.pem}"
TEMPLATE="${BOOT_TEMPLATE:-$ROOT/artifacts/recovery-omamobile-stable-all-final.img}"
RAMDISK="${BOOT_RAMDISK:-$ROOT/boot/ramdisk.cpio.gz}"

if [ ! -f "$KEY" ]; then
    "$ROOT/scripts/gen-avb-key.sh" "$KEY"
fi
exec python3 "$ROOT/tools/repack_boot.py" \
    --template "$TEMPLATE" \
    --kernel "$IMAGE" \
    --dtb "$DTB" \
    --ramdisk "$RAMDISK" \
    --key "$KEY" \
    --output "$OUT"
