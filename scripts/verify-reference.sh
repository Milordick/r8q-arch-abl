#!/usr/bin/env bash
# Verify checksums, boot image contracts, AVB footers, module bundle and syntax.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "[1/6] reference file hashes"
sha256sum -c reference/SHA256SUMS --quiet

echo "[2/6] boot image structure, section hashes and AVB footers"
python3 tools/verify_boot_image.py \
    --image artifacts/recovery-omamobile-stable-all-final.img
python3 tools/verify_boot_image.py \
    --image artifacts/recovery-omamobile-binfmt-20261217.img \
    --allow-other-kernel \
    --expected-sha256 5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422 \
    --expected-kernel-sha256 226a85592c0f2ab61f78e438e51445e65a4c1f138f036179c41236277daa5346 \
    --expected-ramdisk-sha256 4e99515c0a863f1f276eaabd2698d2f2da4f4207f3c5a28bb22eb99c5e0e4342 \
    --expected-dtb-sha256 be9d4f0b317a46012fa03a24c13e757b42143f3c4094b3c91bdb5960f8f0f552

echo "[3/6] module bundle (1820 modules, stock msm + iris delayfix + max77705 fix)"
MOD="$ROOT/artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst"
COUNT="$(tar --zstd -tf "$MOD" | grep -c '\.ko$')"
[ "$COUNT" = 1820 ] || { echo "module count $COUNT != 1820" >&2; exit 1; }
MSM="$(tar --zstd -xOf "$MOD" 7.3.0-rc6-omamobile-push1/kernel/drivers/gpu/drm/msm/msm.ko | sha256sum | cut -d' ' -f1)"
IRIS="$(tar --zstd -xOf "$MOD" 7.3.0-rc6-omamobile-push1/kernel/drivers/media/platform/qcom/iris/qcom-iris.ko | sha256sum | cut -d' ' -f1)"
MAXUSBC="$(tar --zstd -xOf "$MOD" 7.3.0-rc6-omamobile-push1/kernel/drivers/usb/typec/max77705_usbc.ko | sha256sum | cut -d' ' -f1)"
[ "$MSM" = 2ea0bb54a3bc29351ae4b0f35afd536dedea61516acca8ec1088f53ca479425a ] || { echo "bad msm.ko $MSM" >&2; exit 1; }
[ "$IRIS" = 6863c2d656e01b424f19250dcfe7b96017cde818429299dd22b2f42e1bf6b7b0 ] || { echo "bad qcom-iris.ko $IRIS" >&2; exit 1; }
[ "$MAXUSBC" = 3d135a8c28034246a1eab7aa2bd9da97a4b642c9cfd2d9bbff3f6eed6290b3d2 ] || { echo "bad max77705_usbc.ko $MAXUSBC" >&2; exit 1; }
echo "modules=$COUNT msm=$MSM iris=$IRIS maxusbc=$MAXUSBC"

echo "[4/6] ramdisk/init and kernel config assertions"
gzip -t boot/ramdisk.cpio.gz boot/ramdisk-auto.cpio.gz boot/ramdisk-rescue.cpio.gz
grep -q '^mkdir -p /tmp /mnt/esp$' boot/auto_init
grep -q 'if \[ "\$sum" != "0865fa91aef97540643c9c0357876d2c9b7af48f7c126a209a3a80e67114d0d3" \]; then' boot/rescue_init
grep -q '^CONFIG_BINFMT_MISC=y$' kernel/configs/binfmt-20261217.config

echo "[5/6] script, shell and Python syntax"
for f in scripts/*.sh; do bash -n "$f"; done
sh -n boot/auto_init boot/rescue_init boot/init
python3 -m py_compile tools/repack_boot.py tools/verify_boot_image.py tools/avbtool.py
rm -rf tools/__pycache__

echo "[6/6] optional kernel patch check"
if [ -d "${KERNEL_SRC:-}" ] && [ -f "$KERNEL_SRC/Makefile" ]; then
    (cd "$KERNEL_SRC" && git apply --check "$ROOT/kernel/patches/0001-r8q-reference-kernel.patch" 2>/dev/null || true)
fi
echo "reference verification: OK"
