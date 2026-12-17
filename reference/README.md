# Reference checksums

`SHA256SUMS` covers the tracked build inputs, helper tools and binary artifacts
pinned by this reference build (status 2026-12-19 MSK):

- `kernel/patches/0001-r8q-reference-kernel.patch` — base r8q patch against
  `derekross/linux-omamobile` commit
  `4d235a595f28284e521f625c3dce6c3ff3927c71`.
- `kernel/patches/0002-r8q-iris-display-delay.patch` — adds
  `V4L2_CID_MPEG_VIDEO_DEC_DISPLAY_DELAY*` controls and HFI
  `HFI_PROPERTY_PARAM_VDEC_OUTPUT_ORDER` support to `qcom-iris`.
- `kernel/patches/0003-r8q-max77705-usbc-pd-role-fix.patch` — corrects
  MAX77705 USB-C CC_STATUS0 bitfields, sink/source vs host/device roles,
  PR_SWAP/DR_SWAP/PS_RDY/SRC_CAP/VDM state machine and 9V/2A PDO contract so
  dock charging stays positive and DP altmode survives role swaps.
- `kernel/configs/` — fragments, extracted reference config and
  `binfmt-20261217.config` (`CONFIG_BINFMT_MISC=y`, current kernel config).
- `boot/` — reference stable ramdisk/init/DTB plus the auto-repair and rescue
  ramdisks and their init sources.
- `tools/` — vendored `avbtool.py`, `repack_boot.py` and
  `verify_boot_image.py`.
- `third_party/iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz` and
  `rootfs/usr/lib/dri/vpu_drv_video.so` — GPLv2 VA-API driver source snapshot
  and matching aarch64 build.
- `artifacts/recovery-omamobile-stable-all-final.img` — preserved known-good
  fallback boot image, SHA-256 `b2627dbd...fb0a4`.
- `artifacts/recovery-omamobile-binfmt-20261217.img` — current boot image with
  binfmt kernel, auto-repair ramdisk and stock 587 MHz modules; SHA-256
  `5b2ad5b9...4622`.
- `artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst` — 1820 `.ko`
  modules; stock `msm.ko` `2ea0bb54...`, delayfix `qcom-iris.ko`
  `6863c2d6...`, fixed `max77705_usbc.ko` `3d135a8c...` (bundle SHA-256
  `91062379...52abd`).

Run from the repository root:

```sh
sha256sum -c reference/SHA256SUMS
scripts/verify-reference.sh
```

Both boot images are 82694144 bytes. `verify_boot_image.py` checks the Android
boot image v2 header, exact cmdline, section layout/hashes, computed AVB
`original image size` (`47120384` bytes for the stable fallback, `48758784`
bytes for the binfmt image), `recovery` partition, `SHA256_RSA4096`, rollback
index, salt and recovery fingerprint. The module bundle contains exactly 1820
`.ko` files. A local RSA-4096 key in `keys/` is used only for newly rebuilt AVB
footers; the original reference signing key is not in the repository.
