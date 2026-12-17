# Kernel build notes

Base tree: `derekross/linux-omamobile` commit
`4d235a595f28284e521f625c3dce6c3ff3927c71` (`7.3.0-rc6` plus omamobile push1
patches including the RPMh TCS reclaim fixes).

Patches applied in order:

1. `patches/0001-r8q-reference-kernel.patch` (41 files, 107020 bytes,
   SHA-256 `08d92c35...df9ba`): r8q platform DTS/DTSI, DP/USB-C SBU mux,
   `max77705_usbc`, MAX77705 charger/regulator/bypass, Adreno zap fallback and
   dynamic DMA region, DPU/DSI/DP fixes, display clock keep-alive, 7.3.5 audio
   backport (`q6afe`, `q6apm`, `q6asm-dai`, `q6prm`, topology, sm8250 card),
   selected 7.3.5 wireless/QRTR/SPMI/remoteproc/CS-DSP fixes, and the 7.3.5
   Iris backport (reserved IOVA, coherent EOS buffer, power-off locking, HFI
   response handling).
2. `patches/0002-r8q-iris-display-delay.patch` (4 files, 3778 bytes, SHA-256
   `718a3832...49160`): exposes `V4L2_CID_MPEG_VIDEO_DEC_DISPLAY_DELAY` and
   `..._ENABLE` for the decoder; when delay=0 with enable set, sends
   `HFI_PROPERTY_PARAM_VDEC_OUTPUT_ORDER = HFI_OUTPUT_ORDER_DECODE`
   (`0x1203005`), fixing decode-order latency/ordering for VA-API clients.
3. `patches/0003-r8q-max77705-usbc-pd-role-fix.patch` (764 lines, 26229 bytes,
   SHA-256 `46ebfcb4...f48a5f`): fixes `max77705_usbc.c` CC_STATUS0 bitfields
   (CCPinStat [7:6], CCIStat [5:4], CCStat [2:0]) and rewrites PD/role
   handling. Old code misread normal PR_SWAP source->sink as a pin flip and
   reset DP/VDM/PD state; also missed real PD event codes and 9V/2A PDO
   contract handling. Fixed driver separates power/data roles, preserves
   DP/VDM across PR_SWAP, implements DR_SWAP/PS_RDY/SRC_CAP/VDM retries,
   uses larger BC1.2/Rp current limit while sinking, and supports 9V PDO2
   (`2025 mA` input limit, `3000 mA` charge limit). Live test with dock +
   45 W PSU: battery Charging +970..+976 mA, DP-1 1920x1080@144 stable,
   0 xHCI/IOMMU/GPU/SMMU errors.

The source tree is exported with `git archive` (no `.git` directory) so
`CONFIG_LOCALVERSION_AUTO=y` produces no `-g<sha>` suffix; release stays
exactly `7.3.0-rc6-omamobile-push1`.

Configurations:

- `configs/omamobile.config`, `configs/r8q.config`, `configs/r8q-local.config`
  — tracked fragments used with `USE_FRAGMENTS=1`.
- `configs/reference-final.config` — extracted from the original stable kernel
  `Image` (`CONFIG_IKCONFIG=y`), without binfmt_misc.
- `configs/binfmt-20261217.config` — current config, default in
  `scripts/build-kernel.sh`: same source/patches plus `CONFIG_BINFMT_MISC=y`
  (built-in, because binfmt_misc hooks in user_namespace/exec/ucount cannot be
  a module when built as `=n`). It also drops two stale config symbols
  (`GOODIX_GW9558`, `EXTCON_MAX77705`) that no longer exist in this Kconfig
  tree; `olddefconfig` would remove them anyway. Extracted config matches
  `config-binfmt-20261217.config` byte-for-byte.

Build:

```sh
scripts/build-kernel.sh
# old stable kernel config:
KERNEL_CONFIG=$PWD/kernel/configs/reference-final.config scripts/build-kernel.sh
```

`build-kernel.sh` fetches/exports the base commit, applies all three patches, copies
the selected config, runs `olddefconfig`, builds
`Image qcom/sm8250-samsung-r8q.dtb modules`, and packs stripped modules into
`build/kernel-out/modules-7.3.0-rc6-omamobile-push1.tar.zst`. Host tools:
git, make, bash, tar, zstd, LLVM/clang/lld with `LLVM=1`, bc, bison, flex,
openssl, perl, cpio, python3 and standard kernel build dependencies.

Reference hashes (clang 18.1.3 / LLD 18.1.3):

| Item | Size | SHA-256 |
| --- | --- | --- |
| current `Image_binfmt_20261217` | 46017024 | `226a85592c0f2ab61f78e438e51445e65a4c1f138f036179c41236277daa5346` |
| fallback `Image` (reference-final) | 45885952 | `b47d7dd56e76ff80ac4e06742ff0b295b8f2b94e4f02c13075aebe35ac0b4db4` |
| `sm8250-samsung-r8q.dtb` (unchanged) | 175286 | `be9d4f0b317a46012fa03a24c13e757b42143f3c4094b3c91bdb5960f8f0f552` |
| module bundle `modules-...-20261217.tar.zst` | 19 MiB zstd | `910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd` |
| `msm.ko` in bundle (stock 587 MHz) | — | `2ea0bb54a3bc29351ae4b0f35afd536dedea61516acca8ec1088f53ca479425a` |
| `qcom-iris.ko` in bundle (delayfix) | — | `6863c2d656e01b424f19250dcfe7b96017cde818429299dd22b2f42e1bf6b7b0` |
| `max77705_usbc.ko` in bundle (PD/role fix v1) | — | `3d135a8c28034246a1eab7aa2bd9da97a4b642c9cfd2d9bbff3f6eed6290b3d2` |

The exact running kernel is embedded in
`artifacts/recovery-omamobile-binfmt-20261217.img`; a fresh compile can differ
in build id/timestamp and `qcom-iris.ko` binary build while matching behavior.
Two late DP/atomic `msm` follow-up edits from 2026-12-15 were tested only as
the rebuilt stock `msm.ko` shipped in the bundle; source is reproducible from
`0001-r8q-reference-kernel.patch` except for exact build metadata.

The Adreno 650 stays at stock 587 MHz: 670 MHz was unstable under mixed
OpenGL+Vulkan stress even with Mesa 26.3.2; stock 587 MHz passed 4/4 stress
runs. `r8q_no_ppt` caused SMMU `ttbr0=0` faults and is not used.

The `max77705_usbc` fix is module-only: the checked-in kernel `Image` and DTB
bytes are unchanged (it is built as an external module, not linked into
`Image`), while rebuilding from source with patch 0003 produces the fixed
module. The exact tested module binary is in the bundle. Do not plug a client
USB gadget (`cdc_ncm`) into the USB-C dock hub while using DP: its
re-enumeration storm destabilizes the dock hub/PD and can break initial DP
link training; use LAN/Wi-Fi networking instead.

The VA-API user-space driver is separate from the kernel: see
`third_party/README.md`, `third_party/iris-vaapi/` and
`rootfs/usr/lib/dri/vpu_drv_video.so` (dumbfix build `3e1f46c4...`).
