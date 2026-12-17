#!/usr/bin/env bash
# Safely flash an r8q recovery image to /dev/sda24 from a running Arch system.
# Usage: sudo scripts/flash-recovery.sh IMAGE [TARGET=/dev/sda24] --yes
# Refuses wrong header/size, backs up the old partition, verifies readback.
set -euo pipefail
if [ "${3:-}" != "--yes" ]; then
    echo "usage: $0 IMAGE /dev/sda24 --yes" >&2
    exit 2
fi
IMG="$1"; TARGET="${2:-/dev/sda24}"
[ -f "$IMG" ] || { echo "missing image: $IMG" >&2; exit 1; }
[ -b "$TARGET" ] || { echo "not a block device: $TARGET" >&2; exit 1; }
HEADER="$(od -An -tx1 -N8 "$IMG" | tr -d ' \n')"
[ "$HEADER" = "414e44524f494421" ] || { echo "not an ANDROID! boot image" >&2; exit 1; }
[ "$(stat -c %s "$IMG")" = 82694144 ] || { echo "unexpected image size" >&2; exit 1; }
SIZE="$(blockdev --getsize64 "$TARGET")"
[ "$SIZE" -ge 82694144 ] || { echo "target too small: $SIZE" >&2; exit 1; }
BAK="/root/sda24-backup-$(date +%Y%m%d-%H%M%S).img"
echo "backing up $TARGET ($SIZE bytes) to $BAK"
dd if="$TARGET" of="$BAK" bs=4M conv=fsync status=progress
sync
echo "flashing $IMG to $TARGET"
dd if="$IMG" of="$TARGET" bs=4M conv=fsync status=progress
sync
NEW="$(sha256sum "$IMG" | cut -d' ' -f1)"
GOT="$(dd if="$TARGET" bs=4M count=$(((82694144 + 4194304 - 1) / 4194304)) status=none | head -c 82694144 | sha256sum | cut -d' ' -f1)"
[ "$NEW" = "$GOT" ] || { echo "readback hash mismatch: $GOT != $NEW" >&2; exit 1; }
echo "flashed OK sha256=$NEW backup=$BAK"
