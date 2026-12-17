# Third-party sources

## iris-vaapi (VA-API decode driver)

- `iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz` (514152 bytes, SHA-256
  `835c3975c86116a373d870e720a3b279b8b85f08070de573d3ab7dc794f8fc2e`) is a
  snapshot of the GPLv2 `iris-vaapi` / `vpu-vaapi` experimental VA-API driver
  (upstream: `https://github.com/CFM880/iris-vaapi`, version 0.2.0 line,
  `COPYING` is GNU GPL v2).
- Modifications in this snapshot target the SM8250/r8q stack: MSM DRM dumb
  buffer surface backings and dump-fix (`dumbfix`) handling of V4L2
  `sizeimage` 4096-byte trailing padding in `src/decode/decode.c` and
  `src/decode/surface.c` (clamps trailing padding for frames such as 896x480
  instead of dropping them), plus qcom-iris platform setup.
- Prebuilt aarch64 driver: `rootfs/usr/lib/dri/vpu_drv_video.so` (429416
  bytes, SHA-256 `3e1f46c456b5eba195721fdff4151fd5636dbb408789ecde170551af342ea675`).
- Build/install inside source: `make -j"$(nproc)"` and run `install-system.sh`
  as root; it installs the driver into libva `driverdir` and copies
  `99-qcom-iris.conf` + `99-qcom-iris-dmaheap.rules` (both also tracked in
  `rootfs/etc/`). Test with
  `LIBVA_DRIVER_NAME=vpu VPU_PLATFORM=qcom-iris vainfo`.
- The corresponding kernel-side changes are patches `0001` (Iris 7.3.5
  backport) and `0002` (decoder display-delay/output-order) under
  `kernel/patches/`.

## Desktop assets

`desktop/` contains the end-4 dots-hyprland `ii` archive and Bibata cursor
archive used during bring-up; see `desktop/README.md`.
