# Proprietary firmware

No Qualcomm/Samsung firmware binaries are shipped in this repository. Copy the
following files from your own SM-G780G (r8q) stock firmware or from an existing
r8q installation into `/lib/firmware/qcom/sm8250/samsung/r8q/` (root:root,
mode 0644):

- `a650_zap.mbn` — Samsung-signed Adreno zap shader (from your own device;
  TrustZone accepts only the Samsung signature).
- `adsp.mbn`, `cdsp.mbn`, `slpi.mbn` — ADSP/CDSP/SLPI firmware used by audio,
  sensors and the DSPs.
- `venus.mbn` — Venus codec firmware.
- `adspr.jsn`, `adspua.jsn`, `cdspr.jsn`, `modemr.jsn`, `slpir.jsn`, `slpius.jsn`
  — service registry files; the text copies are also in `rootfs/usr/lib/firmware/`.

Reference SHA-256 values (from the working SM-G780G unit, firmware files in
lowercase `samsung/r8q/`):

```text
c7cb0326ef0b0d839191c63985df066ef3103143b2c2ea78fe2f4397d42ab03f  a650_zap.mbn
a27a68f78646f501ce19cd02e9eab33faec81f4852ccfc0bafa7df0293943fd0  adsp.mbn
e1b3474fa25e6a295a2c8ab33136f86620ba17477cdf46442dcf8075e98a74ed  cdsp.mbn
054c18c9983240cdabd920ec5986721f4eafdc22654bfde5455f367376a619e2  slpi.mbn
1d52a42ce3de98002b64b586aedcfab71b0219fd1e698b16c034f0e63a79046e  venus.mbn
4781dc9312fa017b0e611c752dae2183c0f205af8300b28417a496dae511b0a5  adspr.jsn
d6c6376f53e5449eb4f7b9e5a30679ebc2a9afaad28c13ff171f979e7b1af1f6  adspua.jsn
15e148599165b38f68e62302d63c87caa5f0b164deb81aa419bbb4ecf920bc4b  cdspr.jsn
4f6282f7eeec171428ca30fb82510e741764788e73c6b9ab58aea18682256467  modemr.jsn
5343b1141c19ab1e1d22583941e05984834f7c8060de92212b3cc330b370a65b  slpir.jsn
68e78c2cca89c18931ca1b241abf277bda1b75d939d8a8573bfabc43f049ed26  slpius.jsn
```

Check them after copying with `scripts/verify-firmware.sh` (or pass another
directory). Wi-Fi QCA6390, Bluetooth QCA6390, Adreno a650 GPU and regulatory
data firmware come from the `linux-firmware` package installed by
`rootfs/packages-explicit.txt`.

`vpu_drv_video.so` is **not** a proprietary firmware `.mbn`: it is the GPLv2
VA-API decode driver shipped in `rootfs/usr/lib/dri/` with source in
`third_party/iris-vaapi/`. It uses the `venus.mbn` and `qcom-iris` kernel
module listed above.

Do not copy proprietary `.mbn` files into a public git repository. If the
files are absent the display can still come up through simpledrm, but msm/GPU,
Venus codecs and DSP/audio will not probe.
