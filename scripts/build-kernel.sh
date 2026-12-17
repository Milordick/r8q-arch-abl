#!/usr/bin/env bash
# Build the r8q reference kernel, DTB and module bundle with LLVM.
#
# Source base: derekross/linux-omamobile commit 4d235a595f28284e521f625c3dce6c3ff3927c71
# plus kernel/patches/0001-r8q-reference-kernel.patch,
# kernel/patches/0002-r8q-iris-display-delay.patch and
# kernel/patches/0003-r8q-max77705-usbc-pd-role-fix.patch.
# KERNEL_CONFIG defaults to kernel/configs/binfmt-20261217.config (current
# CONFIG_BINFMT_MISC=y build); set KERNEL_CONFIG=.../reference-final.config
# for the original pre-binfmt reference kernel.
# The source tree is exported with `git archive` (no .git directory), so
# CONFIG_LOCALVERSION_AUTO produces no -g<sha> suffix and the release string
# stays exactly 7.3.0-rc6-omamobile-push1, matching the reference modules.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMMIT="4d235a595f28284e521f625c3dce6c3ff3927c71"
URL="${KERNEL_REPO_URL:-https://github.com/derekross/linux-omamobile.git}"
BUILD="${BUILD_DIR:-$ROOT/build}"
SRC="${KERNEL_SRC:-$BUILD/linux-src}"
OUT="${KERNEL_OUT:-$BUILD/kernel-out}"
CACHE="${KERNEL_GIT_CACHE:-$BUILD/linux-omamobile.git}"
JOBS="${JOBS:-$(nproc)}"
RELEASE="7.3.0-rc6-omamobile-push1"
PATCH="$ROOT/kernel/patches/0001-r8q-reference-kernel.patch"
PATCH_IRIS="$ROOT/kernel/patches/0002-r8q-iris-display-delay.patch"
PATCH_MAX="$ROOT/kernel/patches/0003-r8q-max77705-usbc-pd-role-fix.patch"
CONFIG="${KERNEL_CONFIG:-$ROOT/kernel/configs/binfmt-20261217.config}"

mkdir -p "$BUILD"
if [ ! -f "$SRC/Makefile" ]; then
    if [ ! -d "$CACHE" ]; then
        git clone --bare "$URL" "$CACHE"
    fi
    if ! git -C "$CACHE" cat-file -e "${COMMIT}^{commit}" 2>/dev/null; then
        git -C "$CACHE" fetch --depth=1 origin "$COMMIT" || true
    fi
    git -C "$CACHE" cat-file -e "${COMMIT}^{commit}"
    rm -rf "$SRC"
    mkdir -p "$SRC"
    git -C "$CACHE" archive "$COMMIT" | tar -x -C "$SRC"
fi

if [ ! -f "$SRC/drivers/usb/typec/max77705_usbc.c" ]; then
    (cd "$SRC" && git apply "$PATCH")
else
    echo "kernel patch already present in $SRC"
fi
if ! grep -q 'display_delay_enable' "$SRC/drivers/media/platform/qcom/iris/iris_instance.h" 2>/dev/null; then
    (cd "$SRC" && git apply "$PATCH_IRIS")
else
    echo "iris display-delay patch already present in $SRC"
fi
if ! grep -q 'CC_STATUS0_CCPINSTAT' "$SRC/drivers/usb/typec/max77705_usbc.c" 2>/dev/null; then
    (cd "$SRC" && git apply "$PATCH_MAX")
else
    echo "max77705 usbc pd-role fix already present in $SRC"
fi

mkdir -p "$OUT"
if [ "${USE_FRAGMENTS:-0}" = 1 ]; then
    make -C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 defconfig
    "$SRC/scripts/kconfig/merge_config.sh" -O "$OUT" -m "$OUT/.config" \
        "$ROOT/kernel/configs/omamobile.config" \
        "$ROOT/kernel/configs/r8q.config" \
        "$ROOT/kernel/configs/r8q-local.config"
    make -C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig
else
    cp "$CONFIG" "$OUT/.config"
    make -C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig
fi

make -C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 -j"$JOBS" \
    Image qcom/sm8250-samsung-r8q.dtb modules
KREL="$(cat "$OUT/include/config/kernel.release")"
if [ "$KREL" != "$RELEASE" ]; then
    echo "unexpected kernel release '$KREL' (expected '$RELEASE')" >&2
    exit 1
fi

cp "$OUT/arch/arm64/boot/Image" "$OUT/Image"
cp "$OUT/arch/arm64/boot/dts/qcom/sm8250-samsung-r8q.dtb" \
   "$OUT/sm8250-samsung-r8q.dtb"
rm -rf "$OUT/modules-staging"
make -C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 \
    INSTALL_MOD_PATH="$OUT/modules-staging" INSTALL_MOD_STRIP=1 modules_install
rm -rf "$OUT/mod.tar"
mkdir -p "$OUT/mod.tar"
tar -C "$OUT/modules-staging/lib/modules" -cf "$OUT/mod.tar" "$RELEASE"
tar -C "$OUT/mod.tar" -I 'zstd -T0 -19' -cf "$OUT/modules-$RELEASE.tar.zst" "$RELEASE"
rm -rf "$OUT/mod.tar"
echo "kernel:  $OUT/Image"
echo "dtb:     $OUT/sm8250-samsung-r8q.dtb"
echo "modules: $OUT/modules-$RELEASE.tar.zst"
sha256sum "$OUT/Image" "$OUT/sm8250-samsung-r8q.dtb" "$OUT/modules-$RELEASE.tar.zst"
