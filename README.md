<p align="center">
  <img src="assets/logo.svg" width="112" height="112" alt="r8q-arch-abl logo">
</p>

<h1 align="center">r8q-arch-abl</h1>

<p align="center">
  <b>Arch Linux ARM on Samsung Galaxy S20 FE 4G (r8q) — booted directly by stock Samsung ABL</b><br>
  <sub>Arch Linux ARM на Samsung Galaxy S20 FE 4G (r8q) — загрузка напрямую стоковым Samsung ABL</sub>
</p>

<p align="center">
  <a href="#russian"><img src="https://img.shields.io/badge/%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-%D0%A7%D0%B8%D1%82%D0%B0%D1%82%D1%8C_README-1f6feb?style=for-the-badge&logo=readme&logoColor=white" alt="Читать README на русском"></a>
  <a href="INSTALL.md"><img src="https://img.shields.io/badge/Install-guide-238636?style=for-the-badge&logo=gitbook&logoColor=white" alt="First-time installation guide"></a>
  <a href="https://github.com/Milordick/r8q-arch-abl/releases"><img src="https://img.shields.io/badge/Releases-6e40c9?style=for-the-badge&logo=github&logoColor=white" alt="Releases"></a>
</p>

<p align="center"><sub><b>English</b> · <a href="#russian">Русский</a> · <a href="README.ru.md">README.ru.md</a></sub></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/cards/device-dark.svg">
    <img src="assets/cards/device-light.svg" width="360" alt="Device: Galaxy S20 FE 4G — SM-G780G, r8q, SM8250">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/cards/boot-dark.svg">
    <img src="assets/cards/boot-light.svg" width="360" alt="Boot chain: stock Samsung ABL — recovery /dev/sda24, BCB misc">
  </picture>
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/cards/kernel-dark.svg">
    <img src="assets/cards/kernel-light.svg" width="360" alt="Kernel: Linux 7.3.0-rc6 omamobile-push1 with binfmt_misc">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/cards/rootfs-dark.svg">
    <img src="assets/cards/rootfs-light.svg" width="360" alt="Root filesystem: Arch Linux ARM — journaled ext4 with automatic e2fsck">
  </picture>
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/cards/display-dark.svg">
    <img src="assets/cards/display-light.svg" width="360" alt="Display and GPU: DSI 120 Hz, DisplayPort 144 Hz, Adreno 650, Mesa 26.3.2">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/cards/usbc-dark.svg">
    <img src="assets/cards/usbc-light.svg" width="360" alt="USB-C and Power Delivery: MAX77705 role fix — dock charging and DisplayPort Alt Mode">
  </picture>
</p>

<a id="english"></a>

Arch Linux ARM reference build for the Samsung Galaxy S20 FE 4G (SM-G780G,
codename r8q, SM8250), booted by the stock Samsung ABL from the recovery
partition (`/dev/sda24`) with a mainline Linux 7.3.0-rc6 omamobile kernel.
Mu-Silicium / UEFI is not used.

> **Model note:** **SM-G780G is the Galaxy S20 FE 4G** (LTE, Snapdragon 865) —
> it has **no 5G modem**. The 5G models are SM-G781B / SM-G781U / etc.; do not
> flash firmware or images intended for other models.

Reference system date: 2026-12-19 (MSK). All paths below are relative to the
repository root unless noted. Latest functional change: MAX77705 USB-C/PD/DP
role fix v1, 2026-12-17 23:10 MSK.

> **First-time installation from stock Android:** follow the complete
> step-by-step guide [`INSTALL.md`](INSTALL.md) / [`INSTALL.ru.md`](INSTALL.ru.md)
> (EN/RU). It covers LineageOS Recovery root-ADB bootstrap, backups, Arch
> rootfs installation on `sda36`, flashing `sda24` and the `misc` BCB, first
> boot, updates, recovery, rollback to stock and emergency exit from critical
> Download Mode after a bad kernel flash. Prebuilt boot images and the matching
> module bundle are attached to [Releases](https://github.com/Milordick/r8q-arch-abl/releases).

## 1. Current build identity

| Item | Value |
| --- | --- |
| Device | Samsung Galaxy S20 FE 4G, SM-G780G, r8q, SM8250 |
| Bootloader | Stock Samsung ABL, unlocked (orange), boot partition `/dev/sda24` (`recovery`) |
| Kernel release | `7.3.0-rc6-omamobile-push1` (current build #1, 2026-12-17) |
| Kernel base | `derekross/linux-omamobile` commit `4d235a595f28284e521f625c3dce6c3ff3927c71` |
| Kernel patches | `0001-r8q-reference-kernel.patch` (41 files, SHA-256 `08d92c35...df9ba`) + `0002-r8q-iris-display-delay.patch` (4 files, `718a3832...49160`) + `0003-r8q-max77705-usbc-pd-role-fix.patch` (764 lines, 26229 bytes, `46ebfcb4...f48a5f`) |
| Current kernel config | `kernel/configs/binfmt-20261217.config` (`CONFIG_BINFMT_MISC=y`, SHA-256 `4801eae2...1a3f0`); matches extracted `/proc/config.gz` |
| Current kernel `Image` | 46017024 bytes, SHA-256 `226a85592c0f2ab61f78e438e51445e65a4c1f138f036179c41236277daa5346` |
| DTB | `sm8250-samsung-r8q.dtb`, 175286 bytes, SHA-256 `be9d4f0b317a46012fa03a24c13e757b42143f3c4094b3c91bdb5960f8f0f552` |
| Current boot image | `artifacts/recovery-omamobile-binfmt-20261217.img`, 82694144 bytes, SHA-256 `5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422`, AVB original size `48758784` |
| Fallback boot image | `artifacts/recovery-omamobile-stable-all-final.img`, 82694144 bytes, SHA-256 `b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4`, AVB original size `47120384` |
| Auto-repair ramdisk | `boot/ramdisk-auto.cpio.gz`, 2556916 bytes, SHA-256 `4e99515c...e4342`; source `boot/auto_init` (5698 bytes, `73b8d8fa...c07fa6`) |
| Rescue ramdisk | `boot/ramdisk-rescue.cpio.gz`, 2716877 bytes, SHA-256 `310315cc...c0af0`; source `boot/rescue_init` (3719 bytes, `b5f5ca3a...d3e4b`) |
| Module bundle | `artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst`, 1820 `.ko`, 19256284 bytes, SHA-256 `910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd` |
| `msm.ko` in bundle | SHA-256 `2ea0bb54a3bc29351ae4b0f35afd536dedea61516acca8ec1088f53ca479425a` (Adreno 650 stock 587 MHz) |
| `qcom-iris.ko` in bundle | SHA-256 `6863c2d656e01b424f19250dcfe7b96017cde818429299dd22b2f42e1bf6b7b0` (7.3.5 backport + display-delay/output-order fix) |
| `max77705_usbc.ko` in bundle | SHA-256 `3d135a8c28034246a1eab7aa2bd9da97a4b642c9cfd2d9bbff3f6eed6290b3d2` (PD/CC bitfield + role/PDO fix v1, 50184 bytes) |
| VA-API driver | `rootfs/usr/lib/dri/vpu_drv_video.so`, 429416 bytes, SHA-256 `3e1f46c456b5eba195721fdff4151fd5636dbb408789ecde170551af342ea675`; source `third_party/iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz` |
| Root filesystem | `/dev/sda36`, journaled ext4 label `arch-r8q` (`has_journal`, state clean, 0 `EXT4-fs error`), Arch Linux ARM aarch64, 164 explicit base packages (`rootfs/packages-explicit.txt`) |
| Ext4 recovery | Journal enabled 2026-12-17; `/root/rescue-fsck.log` final `rc=0`; normal boot auto-checks dirty superblock and runs `e2fsck` |
| Display stack | mainline `msm`, S6E3FC3 DSI 1080x2400@120, DP over USB-C up to 1920x1080@144 |
| Desktop | Hyprland + Quickshell `ii` (end-4 dots customisation), `coshick` uid 1000, getty autologin on tty1 |
| GPU stack | Mesa 26.3.2, freedreno/turnip, OpenGL 4.6 and Vulkan 1.3, stock 587 MHz |

The boot image, binfmt kernel, ext4 auto-repair, `qcom-iris` delayfix and
VA-API dumbfix were verified on the working SM-G780G unit on 2026-12-17:
`/dev/sda24` read back SHA-256 `5b2ad5b9...4622`, `/proc/config.gz` has
`CONFIG_BINFMT_MISC=y`, `/proc/sys/fs/binfmt_misc` is mounted with
`status=enabled`, H.264 VA-API 896x480 was bit-exact and YouTube 60fps H.264
played with zero kernel WARN/GPU fault. `max77705_usbc` fix v1 was verified
after install and two clean reboots at 2026-12-17 23:10 MSK with dock + 45 W
PSU: battery `Charging` +970..+976 mA (was Discharging -720..-784 mA),
`max77705-charger online=1 ilim=2025000`, SRCCAP PDO1..5 received, PDO2 9V/2A
selected, DR_SWAP + VDM DP configure/HPD worked, DP-1 1920x1080@144 active,
typec `power_role sink` / `data_role host`, 0 xHCI/IOMMU/GPU/SMMU errors.
At 2026-12-19 14:08 MSK the phone was offline on the local LAN (no route,
no Samsung USB device), so this repository refresh is validated from local
artifacts plus the last verified boot/RESUME logs.

## 2. Repository layout

```text
.
├── README.md / README.ru.md   Bilingual documentation (EN / RU)
├── INSTALL.md / INSTALL.ru.md Full first-time flashing/install guide (EN / RU)
├── LICENSE                    GPL-3.0
├── assets/                    Minimalist SVG logo and README feature cards
├── artifacts/                 Boot images (current + fallback) and module bundle
├── boot/                      Reference, auto-repair and rescue ramdisks/inits, DTB, ABL notes
├── desktop/                   Third-party dotfiles/cursor archives used at bring-up
├── firmware/                  Proprietary firmware policy, paths and SHA-256 list
├── kernel/                    Kernel patches 0001/0002/0003, configs and kernel notes
├── reference/SHA256SUMS       Checksums of tracked inputs, tools and artifacts
├── rootfs/                    Arch rootfs overlay, packages, system configs, VA-API driver
├── scripts/                   Build, verify, flash, rootfs-install and bootstrap helpers
├── third_party/               GPLv2 iris-vaapi source snapshot and third-party notes
└── tools/                     Vendored avbtool, boot image pack/verify tools
```

## 3. Reference build procedure

The build has five parts: kernel/DTB, module bundle, ABL-safe boot image,
VA-API driver, and Arch rootfs overlay. The 30 GB rootfs image is not stored;
package lists, overlay configs and third-party archives are tracked instead.

### 3.1 Host prerequisites

- x86_64 or arm64 Linux host with git, make, bash, tar, zstd, python3, openssl,
  bc, bison, flex, perl, cpio, gcc/LLVM toolchain.
- Kernel build uses `ARCH=arm64 LLVM=1` (clang + lld); reference binaries were
  built with clang 18.1.3 / lld 18.1.3. Newer LLVM changes build id/timestamp,
  not behavior.
- `tools/avbtool.py` is vendored (AOSP Apache-2.0/MIT header preserved) and
  needs Python 3 only. `tools/repack_boot.py` and `verify_boot_image.py` are
  self-contained Python 3 scripts.
- First-time flashing needs an unlocked bootloader and a verified `/dev/sda24`
  backup; from a running Arch use `scripts/flash-recovery.sh`, from Download
  mode use `samloader`/Heimdall/Odin to write only the `recovery` partition.
- Never flash these images to `boot` (`/dev/sda23`); target is `recovery`
  (`/dev/sda24`, 82694144 bytes).

### 3.2 Kernel and DTB

```sh
scripts/build-kernel.sh
# original pre-binfmt kernel config:
KERNEL_CONFIG=$PWD/kernel/configs/reference-final.config scripts/build-kernel.sh
```

The script:

1. Uses `build/linux-omamobile.git` as a bare cache; clones
   `https://github.com/derekross/linux-omamobile.git` and checks out commit
   `4d235a595f28284e521f625c3dce6c3ff3927c71` if missing.
2. Exports the commit with `git archive` into `build/linux-src` (no `.git`).
   This keeps `CONFIG_LOCALVERSION_AUTO=y` from adding `-g<sha>`, so the
   release and module path stay exactly `7.3.0-rc6-omamobile-push1`.
3. Applies `kernel/patches/0001-r8q-reference-kernel.patch`,
   `0002-r8q-iris-display-delay.patch` (V4L2 display-delay controls + HFI
   output-order for `qcom-iris`) and `0003-r8q-max77705-usbc-pd-role-fix.patch`
   (correct CC_STATUS0 bitfields, power/data roles, PR_SWAP/DR_SWAP/VDM/PD
   handling, 9V/2A PDO input limit).
4. Copies the selected config (default `kernel/configs/binfmt-20261217.config`,
   or `KERNEL_CONFIG=.../reference-final.config`) to `build/kernel-out/.config`
   and runs `olddefconfig`. `USE_FRAGMENTS=1` regenerates from `defconfig` plus
   `omamobile.config`, `r8q.config`, `r8q-local.config`.
5. Builds `Image qcom/sm8250-samsung-r8q.dtb modules`, checks the release
   string, installs stripped modules into staging and writes
   `build/kernel-out/modules-7.3.0-rc6-omamobile-push1.tar.zst`.

Current config differs from `reference-final.config` by `CONFIG_BINFMT_MISC=y`
and removal of two stale Kconfig symbols (`GOODIX_GW9558`, `EXTCON_MAX77705`)
already dropped by `olddefconfig`. The checked-in boot image carries the exact
running kernel bytes (`Image` SHA-256 `226a8559...`); a fresh compile may differ
in build id/timestamp. Two late DP/atomic `msm` edits only exist as the tested
stock `msm.ko` binary (`2ea0bb54...`), included in the module bundle; the other
1819 modules are reproducible from the tracked source patches (modulo build
metadata). `msm.ko` stays at stock 587 MHz
(670 MHz was unstable under mixed GL+Vulkan stress; `r8q_no_ppt` caused SMMU
`ttbr0=0` faults and is not used).

### 3.3 ABL-safe boot images and ramdisks

Current binfmt + auto-repair image (equivalent to the extracted current kernel
and ramdisk):

```sh
scripts/gen-avb-key.sh
BOOT_RAMDISK=boot/ramdisk-auto.cpio.gz scripts/build-bootimg.sh \
    build/kernel-out/Image build/kernel-out/sm8250-samsung-r8q.dtb build/recovery-binfmt.img
python3 tools/verify_boot_image.py --image build/recovery-binfmt.img --allow-other-kernel
```

Fallback reference image (simple reference ramdisk, old config):

```sh
KERNEL_CONFIG=$PWD/kernel/configs/reference-final.config scripts/build-kernel.sh
scripts/build-bootimg.sh build/kernel-out/Image build/kernel-out/sm8250-samsung-r8q.dtb build/recovery-ref.img
python3 tools/verify_boot_image.py --image build/recovery-ref.img --allow-other-kernel
```

`tools/repack_boot.py` reads every header field from the template
(`artifacts/recovery-omamobile-stable-all-final.img`) and keeps all fields
except section sizes and image id: page size 4096, header 1660, addresses
`0x8000`/`0x01000000`/`0x100`/`0x01F00000`, OS version `536871338`
(`0x200001AA`), exact cmdline
`console=tty0 console=ttyGS0 consoleblank=0 clk_ignore_unused pd_ignore_unused panic=10 softlockup_panic=1 rdinit=/init efi=noruntime`,
partition `recovery`, `82694144` bytes, AVB `SHA256_RSA4096`, rollback index
`1796083200`, salt `c87c8f874194bd7fde350e71426ac253760df3146460905df3fc630afc2a0322`,
recovery fingerprint property. Sections are page-aligned in order: header,
kernel, ramdisk, DTB, then AVB footer. `AVB original image size` is the padded
section total: `48758784` for the current binfmt image and `47120384` for the
fallback image. Unlocked ABL accepts any RSA-4096 key; the original reference
signing key is lost and not in the repository, so a fresh `keys/` key gives the
same unsigned prefix and a different footer signature.

Tracked ramdisks:

- `boot/ramdisk.cpio.gz` (1051849 bytes, `3f00910b...`, source `boot/init`
  `7749e354...`) — reference stable switch_root init with BusyBox; finds GPT
  `userdata`, mounts ext4, executes systemd, NCM/telnet rescue on failure.
- `boot/ramdisk-auto.cpio.gz` (2556916 bytes, `4e99515c...`, source
  `boot/auto_init` `73b8d8fa...`) — current normal boot ramdisk embedded in
  `recovery-omamobile-binfmt-20261217.img`; adds `/usr/bin/e2fsck` and libs,
  creates `/tmp` and `/mnt/esp`, checks superblock `state` at offset `1082`
  (`1` clean) and `feature_incompat` at offset `1120` (recover bit `4`), runs
  `e2fsck -p` then fallback `e2fsck -f -y` only if dirty, logs to
  `/tmp/auto-fsck.log` and best-effort ESP `/logs/auto-fsck.txt`, then mounts
  and switch_roots to systemd.
- `boot/ramdisk-rescue.cpio.gz` (2716877 bytes, `310315cc...`, source
  `boot/rescue_init` `b5f5ca3a...`) — offline rescue: `e2fsck -f -y` passes,
  debugfs rmdir fallback for stale mesa shader cache dir, `tune2fs -O has_journal
  -J size=64`, final fsck, writes `/root/rescue-fsck.log`, verifies
  `/root/recovery-auto-20261216.img` SHA-256 `0865fa91...` (FIXED2 auto image),
  restores it to `/dev/sda24`, syncs and reboots; on failure exposes NCM gadget
  and telnet. If using rescue with the current binfmt image, copy that image to
  `/root/recovery-auto-20261216.img` and update the embedded SHA-256 in
  `rescue_init` before rebuilding the ramdisk.

### 3.4 Rootfs, packages, modules, firmware and VA-API

From a host:

```sh
scripts/install-rootfs.sh /dev/sdX ArchLinuxARM-aarch64-latest.tar.gz /mnt/r8qroot --yes
```

The script formats target as journaled ext4 label `arch-r8q`, extracts Arch
Linux ARM aarch64, copies `rootfs/`, renames `alarm` to `coshick` uid/gid 1000,
creates `/home/alarm -> coshick`, hostname `s20fe`, swapfile, enables reference
units. Set `ROOT_PASSWORD` to avoid default `root`; change it after first login.
When `userdata` is only reachable inside LineageOS Recovery, the first-time
guide uses `scripts/bootstrap-rootfs.sh` on the mounted target rootfs instead;
see [`INSTALL.md`](INSTALL.md) §6.

Inside target rootfs (arch-chroot with qemu-user or first boot over SSH):

```sh
pacman -Syu
pacman -S --needed - < rootfs/packages-explicit.txt
localedef -i ru_RU -f UTF-8 ru_RU.UTF-8
tar --zstd -xpf artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst -C /lib/modules/
depmod -a 7.3.0-rc6-omamobile-push1
scripts/verify-firmware.sh /lib/firmware/qcom/sm8250/samsung/r8q
```

Proprietary `.mbn` files (adsp/cdsp/slpi/venus/a650_zap) must be copied from
your own device/stock firmware per `firmware/README.md`; they are excluded.
`rootfs/usr/lib/dri/vpu_drv_video.so` is the GPLv2 VA-API driver built from
`third_party/iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz`; its matching
`rootfs/etc/modprobe.d/99-qcom-iris.conf` (`cached_capture=1`) and
`rootfs/etc/udev/rules.d/99-qcom-iris-dmaheap.rules` are installed by the
overlay. VA-API test env: `LIBVA_DRIVER_NAME=vpu VPU_PLATFORM=qcom-iris`
when testing directly.

The overlay files are described in `rootfs/README.md`; `desktop/` has optional
end-4 dots/Bibata tarballs already reflected in checked-in configs. Never put
Wi-Fi passwords, VPN configs, SSH keys, browser profiles or API tokens into the
repository; the Wi-Fi profile is a sanitized example.

### 3.5 Installation, flashing and recovery

1. Back up current `/dev/sda24` (on the reference phone, backups live as
   `/root/sda24-backup-*.img`); verify backup SHA-256.
2. Verify `artifacts/recovery-omamobile-binfmt-20261217.img` SHA-256
   `5b2ad5b9...4622` (and keep fallback `...stable-all-final.img`
   `b2627dbd...fb0a4`).
3. Install rootfs, module bundle, packages and firmware per §3.4. A boot image
   without matching modules shows only simpledrm/black screen.
4. From running Arch: `scripts/flash-recovery.sh IMAGE /dev/sda24 --yes`.
   From Download mode (`04e8:685d`, `SM8250`) use `samloader flash -p RECOVERY
   IMAGE` (or Heimdall/Odin) to write only the recovery partition. If the
   handshake times out with `ODIN`/`Transfer timed out`, re-enter Download mode
   cleanly/replug USB (on a fresh re-entry samloader 3.0.0 detect/PIT/flash
   worked; direct libusb needed `libusb_clear_halt` on EP `0x01`/`0x81` after
   stale handshake attempts). Note `samloader print-pit`/`dump-pit` reboot the
   device unless `--no-reboot` is passed. Reboot after flashing.
5. First boot: auto-repair init checks dirty ext4, runs e2fsck if needed, mounts
   `userdata`, switch_roots to systemd. NetworkManager prefers dock Ethernet
   metric 100, falls back to Wi-Fi `.170` metric 600, USB NCM gadget
   `172.16.42.1/24`. Check `uname -r`, `cat /proc/cmdline`, `modinfo msm`,
   `/proc/sys/fs/binfmt_misc/status` (`enabled`), `systemctl --failed`,
   `dmesg | grep -E "EXT4-fs error|gpu fault"`.
6. If rootfs is corrupted/dirty after power loss, normal init runs `e2fsck`
   automatically and logs to ESP `logs/auto-fsck.txt`; for severe corruption
   use rescue ramdisk workflow (offline fsck + journal + restore auto image +
   `/root/rescue-fsck.log`). Avoid hard resets as debugging tool.

## 4. Verification

```sh
scripts/verify-reference.sh
```

Checks performed:

- `sha256sum -c reference/SHA256SUMS` for kernel patches (0001/0002/0003),
  configs, boot inputs, tools, iris-vaapi source + driver, both boot images
  and module bundle;
- both boot images: 82694144 bytes, boot image v2 header fields, exact cmdline,
  section layout/hashes, computed AVB original image size (`47120384` /
  `48758784`), `recovery`, `SHA256_RSA4096`, rollback index, salt, fingerprint;
- module bundle: exactly 1820 `.ko`, `msm.ko` = `2ea0bb54...`, `qcom-iris.ko` =
  `6863c2d6...`, `max77705_usbc.ko` = `3d135a8c...`;
- gzip integrity of all three ramdisks, key assertions in `auto_init` and
  `rescue_init`, `CONFIG_BINFMT_MISC=y`;
- `bash -n`, `sh -n`, Python compilation for scripts/tools.

A fresh-key repack test with the current kernel, DTB and auto-repair ramdisk
reproduced the first `48758784` bytes of the checked-in binfmt image exactly
and passed AVB footer verification; only public key/signature bytes differed.
Live phone checks on the last verified boots: `/dev/sda24` SHA `5b2ad5b9...`,
`ext4_errs=0`, `/dev/sda36` clean with `has_journal`, `rescue-fsck.log` rc=0,
systemd failed=0, Bluetooth active, Wi-Fi connected, binfmt_misc enabled;
after `max77705_usbc` fix v1 with dock+45 W: Charging +976 mA, DP-1
1920x1080@144, 0 PD/DP/USB/xHCI/SMMU errors.

## 5. Hardware status (reference system)

| Subsystem | Status | Notes |
| --- | --- | --- |
| Boot / storage | Works | Stock ABL orange, `sda24` recovery boot image, UFS LUNs/GPT, journaled ext4 userdata `sda36` |
| Ext4 recovery | Works | Auto dirty check + e2fsck in initramfs; journal `has_journal`; offline rescue flow verified rc=0; 0 `EXT4-fs error` |
| Kernel features | Works | `7.3.0-rc6-omamobile-push1`, `CONFIG_BINFMT_MISC=y` built-in, `/proc/sys/fs/binfmt_misc` mounted enabled |
| Display DSI | Works | S6E3FC3 1080x2400@120, mainline `msm` DPU/DSI, brightness, blank/wake |
| DisplayPort | Works | USB-C dock DP altmode via fixed `max77705_usbc`; 1920x1080@144; DSI/DP auto-switch with DMS debounce; keep client USB gadgets (cdc_ncm) off the dock hub |
| GPU | Works (stock 587 MHz) | Adreno 650 `msm` + freedreno/turnip, Mesa 26.3.2, OpenGL 4.6/Vulkan 1.3; 670 MHz OC not retained |
| CPU / power | Works | SM8250 8 cores, `schedutil`, RPMh TCS wedge fix; cpuidle units; no suspend (s2idle broken on r8q) |
| Touch / keys / haptics | Works | STM FTS5CU56A and Zinitix ZT7650, GPIO keys, volume-key remap, MAX77693 haptic, torch LED |
| Battery / charging | Works | MAX77705 charger + max17042 gauge, bypass charging, low-battery/UVLO guards; with dock + 45 W PSU Charging +970..+976 mA, `ilim=2025000` |
| USB-C PD / role | Works | `max77705_usbc` fix v1: correct CC_STATUS0 bitfields (CCPin/CCI/CCStat), sink/source power role vs host/device data role, PR_SWAP/DR_SWAP/PS_RDY/SRC_CAP/VDM handling, 9V/2A PDO2 -> 2025 mA input limit / 3000 mA charge limit |
| Wi-Fi | Works | QCA6390 PCIe `ath11k_pci` + MHI, NetworkManager, `wifi.powersave=3`, only `usb0` unmanaged |
| Bluetooth | Works | QCA6390 UART `hci_uart`/`btqca`, persistent public address, BlueZ agent, pairing/bonding fixed; Bluetooth headset bonded |
| Ethernet dock | Works | Realtek RTL8153 `r8152` (`enu1u1`), DHCP metric 100 preferred over Wi-Fi; ARP flux suppression; 100 Mbps full duplex on USB2 hub path |
| USB gadget | Works | NCM gadget `172.16.42.1/24` for USB SSH; `Redmi USB` profile reserves `enu1u4` as non-default `172.16.42.2/24` |
| Audio | Works | ADSP/CDSP/SLPI firmware, UCM2 `SamsungGalaxyS2`, PipeWire/WirePlumber, speaker/earpiece/headset/mic; 7.3.5 qdsp6 backport |
| Video codecs (Venus/Iris) | Works | `qcom-iris` delayfix + `vpu_drv_video.so` dumbfix; H.264 VA-API bit-exact 896x480, YouTube 60fps H.264 via VAAPI, 0 GPU fault; HEVC/VP9 driver support exists but Zen prefs disable VP9/WebM/AV1 |
| Camera | Partial | CAMSS + `hi847`/`s5k3l6xx` probe, V4L2 topology/compliance only; no full camera stack/libcamera portal |
| Fingerprint / NFC / sensors | Not enabled | No functional userspace stack in this reference image |
| RTC | Partial | Hardware RTC read-only/1970; `r8q-clock-restore` + NTP timer sync; `allow-set-time` removed to stop SPMI spam |
| Suspend / idle | Disabled by design | s2idle hard-resets SM8250 on this port; `hypridle.conf` has no automatic idle lock/DPMS/suspend |

## 6. Reference configuration notes

- **Ext4 auto-repair**: `auto_init` (embedded in current boot image) checks
  superblock state/recover bit before mount and runs `e2fsck` only when dirty,
  logging to ESP `logs/auto-fsck.txt`; rescue init runs the offline
  fsck+journal flow and records `/root/rescue-fsck.log`. Keep journal enabled
  (`has_journal`); do not format or mount rootfs rw while running fsck.
- **Video/VA-API**: `qcom-iris.ko` delayfix adds display-delay controls and
  output-order property; `vpu_drv_video.so` includes dumb-buffer surfaces and
  4096-byte V4L2 sizeimage trailing-padding clamp (fixes 896x480 frame drops).
  `99-qcom-iris.conf` enables `cached_capture=1`; `99-qcom-iris-dmaheap.rules`
  makes `/dev/dma_heap/system` mode 0666. Zen profile/prefs use VA-API +
  ffvpx-hw; VP9/WebM/AV1 are disabled in the reference Zen prefs because the
  tested reliable path is H.264 VA-API.
- **GPU recovery**: `/etc/udev/rules.d/80-r8q-gpu.rules` deliberately does not
  pin `3d00000.gpu` or `3d6a000.gmu` to `power/control=on`; runtime suspend of
  all CX GDSC voters is required for `a6xx_recover` to collapse the GDSC.
  `r8q-gpu-minfreq.sh` enforces `power/control=auto` and stock 587 MHz ceiling;
  670 MHz is not shipped.
- **Display**: DP 144 Hz configured in Hyprland rules (`DP-1` 1920x1080@144,
  DSI-1 1080x2400@120 scale 2.4); `dp-auto-dsi.py` disables DSI when external
  DP is active and avoids waking DSI/bypass during DPMS-off. Keep DMS debounce.
- **Network**: NetworkManager manages `en*`/`eth*` and Wi-Fi; only `usb0` is
  unmanaged. `Dock Ethernet` DHCP metric 100; Wi-Fi static `.170` metric 600;
  `Redmi USB` manual `172.16.42.2/24`, never-default, IPv6 off;
  `90-r8q-arp-flux.conf` (`arp_ignore=1`, `arp_announce=2`) required when both
  interfaces share subnet.
- **Bluetooth**: `main.conf` sets AlwaysPairable/FastConnectable/
  JustWorksRepairing=always/Experimental/ReconnectAttempts=7/AutoEnable.
  `r8q-bt-config.sh` writes persistent public address
  `/var/lib/omamobile/bt-public-addr`, powers hci0, connectable/bondable;
  `r8q-bt-agent.py` auto-trusts new pairings.
- **Audio**: UCM2 routes MultiMedia1 to PRIMARY_TDM_RX_0 and dual CS35L41;
  VA DMIC MUX0/VA_DEC0 handle internal mic. Proprietary `adsp.mbn`, `cdsp.mbn`,
  `slpi.mbn` required in `/lib/firmware/qcom/sm8250/samsung/r8q/`.
- **Power / USB-C PD**: MAX77705 charger exposes bypass charging and OTG
  VBUS; `r8q-bypass-ctl` controls bypass; charger status reports Discharging
  without VBUS and Not charging in bypass. `max77705_usbc` fix v1 must stay
  loaded: it corrects the CC_STATUS0 bitfields and PD/role handshake so the
  dock's 45 W supply selects 9V/2A PDO2, charging stays positive and DP
  altmode survives PR_SWAP/DR_SWAP.
- **Dock hub with USB gadgets**: do not plug a client USB gadget (`cdc_ncm`,
  for example a phone USB tether) into the USB-C dock hub while DP is active;
  its attach/re-enumeration storm destabilizes the dock hub and causes initial
  DP link-training failures. Use LAN/Wi-Fi networking for auxiliary devices
  attached to the dock.
- **Keyboard/input**: Hyprland uses `us,ru` with `grp:alt_shift_toggle`,
  pointer sensitivity `-0.850`; no terminal autostart; `hypridle.conf` has no
  idle lock/DPMS/suspend listeners; manual `Super+L` lock via Quickshell.

## 7. Known limitations and caveats

- 670 MHz GPU overclock is not retained: the unit is speedbin fuse 0, unstable
  under mixed OpenGL+Vulkan stress even with Mesa 26.3.2; stock 587 MHz passed
  4/4 stress runs. Rare GPU faults under extreme mixed GL+Vulkan concurrency
  remain possible; `power/control=auto` lets kernel recovery succeed while
  Hyprland stays alive (GPU client may report device loss).
- Embedded WebKit pages under XWayland in some apps may fall back to software
  rendering; main RustCord UI uses hardware OpenGL on `FD650`.
- USB-C PD/DP behavior depends on `max77705_usbc` fix v1; the old module
  misread CC_STATUS0 and reset DP/PD state on PR_SWAP (observed negative
  charging and DP link-training failures). In addition, attaching a client
  USB gadget (`cdc_ncm`) to the dock hub causes hub resets and can abort the
  initial DP link training; use LAN/Wi-Fi networking for auxiliary devices.
- VA-API was verified bit-exact for H.264 896x480 and YouTube 60fps H.264; HEVC
  and VP9 driver support exists, but reference Zen prefs disable VP9/WebM/AV1
  and use VA-API/ffvpx-hw for H.264. Some Firefox DOM Decode-error warnings can
  appear during YouTube startup/quality probing while playback continues.
- Camera capture/browser camera, fingerprint, NFC and full sensor stack are not
  included; only probe/audio/display/network/BT/codec paths are claimed.
- Hardware RTC cannot be written; time relies on saved timestamp + NTP. Do not
  add `allow-set-time` to DTS.
- Rescue init in this repo embeds the SHA-256 of the tested FIXED2 auto image
  (`0865fa91...`); updating rescue to restore the current binfmt image requires
  replacing that embedded SHA as documented in `boot/README.md` (the FIXED2
  image itself is not shipped, only its ramdisk/init and current binfmt image).
- Proprietary firmware and signing keys are not redistributable; see
  `firmware/README.md`. The original reference AVB key is lost; local keys in
  `keys/` produce valid footers with identical boot bytes.

## 8. Troubleshooting

| Symptom | Check |
| --- | --- |
| ABL rejects image / no boot | Verify SHA-256, size 82694144, target `/dev/sda24` (`recovery`), header/cmdline with `tools/verify_boot_image.py`; run `scripts/verify-reference.sh`; ensure not `sda23` |
| Critical Download Mode / wrong kernel flashed | Download Mode is recoverable: re-enter it cleanly and flash full stock firmware for SM-G780G per [`INSTALL.md`](INSTALL.md) §11.4 (or flash only a known-good image to `RECOVERY`); never flash the 82 MB image to `boot`/`sda23` |
| Black screen after boot | Confirm module bundle extracted to `/lib/modules/7.3.0-rc6-omamobile-push1`, `depmod` run, `msm.ko` loaded; without modules display stays on simpledrm |
| Download mode handshake timeout | Use fresh Download mode/replug USB; `samloader detect` DVIF should respond; `print-pit`/`dump-pit` reboot unless `--no-reboot`; direct libusb uses `clear_halt` on EP `0x01`/`0x81`; flash only RECOVERY |
| Ext4 corruption / dirty rootfs | Normal auto-repair init runs `e2fsck` when dirty and logs to ESP `logs/auto-fsck.txt`; for severe cases use rescue ramdisk offline fsck+journal+restore and inspect `/root/rescue-fsck.log`; never hard-reset during repair |
| No sound / no DSP | Check lowercase `adsp.mbn`/`cdsp.mbn`/`slpi.mbn` in `samsung/r8q/`; `scripts/verify-firmware.sh`; check `remoteproc` states |
| No Wi-Fi | `nmcli device status`; unmanaged must only contain `usb0`; `wlan0` on `ath11k_pci`; use wifi example profile; check `rfkill` |
| Ethernet not used | `nmcli device status`; `enu1u1` connected via `Dock Ethernet`, default route metric 100, ARP sysctls present; link is 100 Mbps on USB2 path |
| Bluetooth not pairing | `systemctl status bluetooth r8q-bt-config r8q-bt-agent`; `btmgmt info` powered connectable bondable; `/var/lib/omamobile/bt-public-addr` present |
| GPU fault / desktop crash | Do not pin `3d00000.gpu`/`3d6a000.gmu` to `power/control=on`; keep `power/control=auto`, stock 587 MHz `msm.ko`, Mesa 26.3.2 |
| Dock charging negative / DP init fails | Confirm `max77705_usbc.ko` `3d135a8c...` loaded, `dmesg \| grep max77705-usbc` shows SRCCAP PDO2 9V/2110mA, PS_RDY, DR_SWAP, VDM DP configure; remove client USB gadget from dock hub and use LAN/Wi-Fi networking instead |
| VA-API missing / wrong colors | Confirm `qcom-iris.ko` `6863c2d6...`, `/usr/lib/dri/vpu_drv_video.so` `3e1f46c4...`, `99-qcom-iris.conf` `cached_capture=1`, dma_heap udev rule; test `LIBVA_DRIVER_NAME=vpu VPU_PLATFORM=qcom-iris vainfo` |
| binfmt_misc missing | Check kernel config `CONFIG_BINFMT_MISC=y` built-in, `/proc/sys/fs/binfmt_misc/status` = enabled; mount/automount units active |
| Clock wrong | `r8q-clock-restore` and `moscow-time-sync.timer`; hardware RTC read-only by design |

## 9. Upstream and licenses

- Kernel base and omamobile bring-up: `derekross/linux-omamobile`,
  `derekross/omamobile`, commit `4d235a595f28284e521f625c3dce6c3ff3927c71` /
  r8q configs. Kernel and derivative patches are GPL-2.0.
- `iris-vaapi` / `vpu-vaapi` (VA-API driver) is GPLv2, upstream
  `https://github.com/CFM880/iris-vaapi`; modified source snapshot is in
  `third_party/iris-vaapi/`, matching binary in `rootfs/usr/lib/dri/`.
- `tools/avbtool.py` is the AOSP AVB tool (Apache-2.0/MIT header preserved).
- Desktop dotfiles and Bibata cursor tarballs are third-party assets; see their
  licenses in the archives. Repository license is GPL-3.0 for original scripts,
  docs, patches, overlay and GPL-compatible additions.
- Reference tests were run on SM-G780G (r8q) with stock ABL, Mesa 26.3.2 and
  checked-in artifacts. Review all flash/format commands before running; this
  repository does not upload data or modify a device by itself.

## 10. Stock firmware and exact SM-G780G / SER samloader commands

The reference factory firmware was downloaded directly from Samsung FUS with
`samloader 2.2.0` (it is not mirrored in this repository or Releases):
`G780GXXU3CVC2` / `G780GOXM3CVC1` (`G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2`),
region `SER` (Russia), Android 12, archive `G780GXXU3CVC2_SER.zip`
(6,901,412,814 bytes). Browser mirrors:
[SamMobile SM-G780G / SER](https://www.sammobile.com/samsung/galaxy-s20-fe/firmware/SM-G780G/SER/)
and [SamFrew SM-G780G](https://samfrew.com/model/SM-G780G/) — choose build
`G780GXXU3CVC2` / `G780GOXM3CVC1`. Use only **SM-G780G** firmware.

```sh
# Check available versions and download the exact tested firmware from Samsung FUS
samloader check-update --model SM-G780G --region SER --all
samloader download \
  --model SM-G780G --region SER \
  --version "G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2" \
  -o G780GXXU3CVC2_SER.zip

# Extract the five .tar.md5 files (BL, AP, CP, CSC, HOME_CSC)
mkdir -p stock_CVC2 && unzip -o G780GXXU3CVC2_SER.zip -d stock_CVC2
cd stock_CVC2

# Verify MD5 checksums before flashing
samloader verify-md5 \
  BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

Full stock flash from Download Mode with `samloader 2.2.0` (all four slots;
`CSC_*` wipes `userdata`, `HOME_CSC_*` keeps data). Clear the persistent `misc`
BCB first as described in [`INSTALL.md`](INSTALL.md) §11.4:

```sh
samloader flash --wait \
  -b BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -a AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  -c CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -s CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

The reference unit's full stock flash was verified with `odin4` using the same
four files:

```sh
DEV=$(odin4 -l 2>/dev/null | head -n 1); echo "$DEV"
odin4 -b BL_...tar.md5 -a AP_...tar.md5 -c CP_...tar.md5 -s CSC_...tar.md5 -d "$DEV"
```

If `samloader` fails the USB handshake in Download Mode, re-enter Download Mode
and retry, or add `--usb-backend vcom` after `flash`. Emergency wrong-kernel /
critical Download Mode steps are in [`INSTALL.md`](INSTALL.md) §11.4.

## 11. Acknowledgements

- [sitsirK/r8q-arch](https://github.com/sitsirK/r8q-arch) — r8q Arch Linux ARM
  bring-up, DTS/config and initramfs/installer groundwork that this project
  builds upon.
- [derekross/omamobile](https://github.com/derekross/omamobile) and
  [derekross/linux-omamobile](https://github.com/derekross/linux-omamobile) —
  omamobile device configuration and Linux 7.3.0-rc6 omamobile kernel base
  (`4d235a595f28284e521f625c3dce6c3ff3927c71`).
- [CFM880/iris-vaapi](https://github.com/CFM880/iris-vaapi) — GPLv2 VA-API
  driver source.
- Upstream projects: Linux kernel, Arch Linux ARM, Mesa/freedreno, BlueZ,
  PipeWire, NetworkManager, Hyprland, Quickshell / end-4 `dots-hyprland`, and
  LineageOS Recovery (used only as a temporary root-ADB bootstrap).
- [Arch Linux](https://archlinux.org/) — the project emblem uses the official
  Arch Linux logo mark from [Arch artwork](https://archlinux.org/artwork/)
  (see [`assets/README.md`](assets/README.md)).

## 12. Disclaimer

This is an unofficial community project. It is not affiliated with, endorsed by,
or sponsored by Samsung Electronics, Qualcomm, Google, Arch Linux, LineageOS or
the upstream authors; all trademarks belong to their respective owners.
Unlocking the bootloader, flashing custom images or `vbmeta`, formatting
`userdata` and modifying partitions can trip Knox, void warranties, erase all
data and brick the device. Everything is provided "AS IS", without warranty of
any kind, under GPL-3.0. Proprietary firmware, signing keys and personal data
are not included. Proceed at your own risk and only with firmware/images for
**SM-G780G (r8q)**.

---

<a id="russian"></a>

<h1 align="center">r8q-arch-abl · Русский</h1>

<p align="center">
  <b>Arch Linux ARM на Samsung Galaxy S20 FE 4G (r8q) — загрузка напрямую стоковым Samsung ABL</b>
</p>

<p align="center"><sub><a href="#english">↑ English</a> · <b>Русский</b> · <a href="README.ru.md">README.ru.md</a></sub></p>

Эталонная сборка Arch Linux ARM для Samsung Galaxy S20 FE 4G (SM-G780G,
кодовое имя r8q, SM8250). Загрузка идёт через штатный Samsung ABL из раздела
recovery (`/dev/sda24`) с mainline-ядром Linux 7.3.0-rc6 omamobile.
Mu-Silicium / UEFI не используется.

> **Важно по модели:** **SM-G780G — это Galaxy S20 FE 4G** (LTE, Snapdragon 865)
> **без 5G-модема**. 5G-версии — SM-G781B / SM-G781U и другие; не прошивайте
> прошивки и образы, предназначенные для других моделей.

Дата эталонной системы: 2026-12-19 (MSK). Все пути ниже указаны относительно
корня репозитория, если не сказано иное. Последнее функциональное изменение:
исправление USB-C/PD/DP ролей MAX77705 v1, 2026-12-17 23:10 MSK.

> **Первая установка со стокового Android:** полная пошаговая инструкция —
> [`INSTALL.ru.md`](INSTALL.ru.md) / [`INSTALL.md`](INSTALL.md) (RU/EN). В ней
> разобраны bootstrap через LineageOS Recovery с root-ADB, бэкапы, установка
> Arch rootfs на `sda36`, прошивка `sda24` и BCB в `misc`, первая загрузка,
> обновления, восстановление, возврат на сток и аварийный выход из критического
> Download Mode после неправильного ядра. Готовые загрузочные образы и пакет
> модулей прикреплены к [Релизам](https://github.com/Milordick/r8q-arch-abl/releases).

## 1. Текущий состав сборки

| Параметр | Значение |
| --- | --- |
| Устройство | Samsung Galaxy S20 FE 4G, SM-G780G, r8q, SM8250 |
| Загрузчик | Штатный Samsung ABL, разблокирован (orange), загрузочный раздел `/dev/sda24` (`recovery`) |
| Версия ядра | `7.3.0-rc6-omamobile-push1` (текущая сборка #1, 2026-12-17) |
| База ядра | `derekross/linux-omamobile`, коммит `4d235a595f28284e521f625c3dce6c3ff3927c71` |
| Патчи ядра | `0001-r8q-reference-kernel.patch` (41 файл, SHA-256 `08d92c35...df9ba`) + `0002-r8q-iris-display-delay.patch` (4 файла, `718a3832...49160`) + `0003-r8q-max77705-usbc-pd-role-fix.patch` (764 строки, 26229 байт, `46ebfcb4...f48a5f`) |
| Текущий конфиг ядра | `kernel/configs/binfmt-20261217.config` (`CONFIG_BINFMT_MISC=y`, SHA-256 `4801eae2...1a3f0`); совпадает с извлечённым `/proc/config.gz` |
| Текущий `Image` ядра | 46017024 байт, SHA-256 `226a85592c0f2ab61f78e438e51445e65a4c1f138f036179c41236277daa5346` |
| DTB | `sm8250-samsung-r8q.dtb`, 175286 байт, SHA-256 `be9d4f0b317a46012fa03a24c13e757b42143f3c4094b3c91bdb5960f8f0f552` |
| Текущий загрузочный образ | `artifacts/recovery-omamobile-binfmt-20261217.img`, 82694144 байт, SHA-256 `5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422`, AVB original size `48758784` |
| Резервный загрузочный образ | `artifacts/recovery-omamobile-stable-all-final.img`, 82694144 байт, SHA-256 `b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4`, AVB original size `47120384` |
| Ramdisk авто-починки | `boot/ramdisk-auto.cpio.gz`, 2556916 байт, SHA-256 `4e99515c...e4342`; исходник `boot/auto_init` (5698 байт, `73b8d8fa...c07fa6`) |
| Rescue ramdisk | `boot/ramdisk-rescue.cpio.gz`, 2716877 байт, SHA-256 `310315cc...c0af0`; исходник `boot/rescue_init` (3719 байт, `b5f5ca3a...d3e4b`) |
| Пакет модулей | `artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst`, 1820 `.ko`, 19256284 байт, SHA-256 `910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd` |
| `msm.ko` в пакете | SHA-256 `2ea0bb54a3bc29351ae4b0f35afd536dedea61516acca8ec1088f53ca479425a` (Adreno 650, штатные 587 МГц) |
| `qcom-iris.ko` в пакете | SHA-256 `6863c2d656e01b424f19250dcfe7b96017cde818429299dd22b2f42e1bf6b7b0` (backport 7.3.5 + фикс display-delay/output-order) |
| `max77705_usbc.ko` в пакете | SHA-256 `3d135a8c28034246a1eab7aa2bd9da97a4b642c9cfd2d9bbff3f6eed6290b3d2` (фикс v1 битовых полей PD/CC и ролей/PDO, 50184 байта) |
| VA-API драйвер | `rootfs/usr/lib/dri/vpu_drv_video.so`, 429416 байт, SHA-256 `3e1f46c456b5eba195721fdff4151fd5636dbb408789ecde170551af342ea675`; исходник `third_party/iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz` |
| Корневая ФС | `/dev/sda36`, ext4 с журналом, метка `arch-r8q` (`has_journal`, state clean, 0 `EXT4-fs error`), Arch Linux ARM aarch64, 164 базовых явных пакета (`rootfs/packages-explicit.txt`) |
| Восстановление ext4 | Журнал включён 2026-12-17; `/root/rescue-fsck.log` финальный `rc=0`; обычная загрузка проверяет dirty superblock и запускает `e2fsck` |
| Дисплеи | mainline `msm`, S6E3FC3 DSI 1080x2400@120, DP через USB-C до 1920x1080@144 |
| Рабочий стол | Hyprland + Quickshell `ii` (end-4 dots), пользователь `coshick` uid 1000, getty autologin на tty1 |
| Графика | Mesa 26.3.2, freedreno/turnip, OpenGL 4.6 и Vulkan 1.3, штатные 587 МГц |

Загрузочный образ, binfmt-ядро, auto-repair ext4, `qcom-iris` delayfix и
VA-API dumbfix проверены на рабочем SM-G780G 2026-12-17: `/dev/sda24` считается
SHA-256 `5b2ad5b9...4622`, `/proc/config.gz` содержит `CONFIG_BINFMT_MISC=y`,
`/proc/sys/fs/binfmt_misc` смонтирован и `status=enabled`, H.264 VA-API 896x480
побитно совпал, YouTube 60fps H.264 шёл с 0 kernel WARN/GPU fault. Фикс
`max77705_usbc` v1 проверен после установки и двух чистых перезагрузок
2026-12-17 23:10 MSK с доком и БП 45 Вт: батарея `Charging` +970..+976 мА
(было Discharging -720..-784 мА), `max77705-charger online=1 ilim=2025000`,
получены SRCCAP PDO1..5, выбран PDO2 9 В/2 А, прошли DR_SWAP и VDM DP
configure/HPD, DP-1 1920x1080@144 активен, typec `power_role sink` /
`data_role host`, 0 ошибок xHCI/IOMMU/GPU/SMMU. На 2026-12-19 14:08 MSK
телефон был недоступен в локальной LAN (нет маршрута, USB-устройства Samsung
нет), поэтому это обновление репозитория проверено по локальным артефактам и
последним проверенным загрузкам/RESUME-логу.

## 2. Структура репозитория

```text
.
├── README.md / README.ru.md   документация на английском и русском
├── INSTALL.md / INSTALL.ru.md полная инструкция первой установки/прошивки (EN/RU)
├── LICENSE                    GPL-3.0
├── assets/                    минималистичный SVG-логотип и карточки для README
├── artifacts/                 загрузочные образы (текущий и резервный) и пакет модулей
├── boot/                      эталонный, auto-repair и rescue ramdisk/init, DTB, контракт ABL
├── desktop/                   сторонние архивы dotfiles и курсора
├── firmware/                  политика по проприетарной прошивке, пути и SHA-256
├── kernel/                    патчи ядра 0001/0002/0003, конфиги и заметки
├── reference/SHA256SUMS       контрольные суммы входов, инструментов и артефактов
├── rootfs/                    оверлей Arch rootfs, пакеты, системные конфиги, VA-API драйвер
├── scripts/                   сборка, проверка, прошивка, установка rootfs и bootstrap
├── third_party/               исходники GPLv2 iris-vaapi и заметки
└── tools/                     avbtool и утилиты упаковки/проверки boot-образа
```

## 3. Порядок эталонной сборки

Сборка состоит из пяти частей: ядро/DTB, пакет модулей, ABL-совместимый
загрузочный образ, VA-API драйвер и оверлей Arch rootfs. Готовый образ rootfs
на 30 ГБ не хранится; отслеживаются списки пакетов, конфиги оверлея и сторонние
архивы.

### 3.1 Требования к хосту

- Linux-хост x86_64 или arm64 с git, make, bash, tar, zstd, python3, openssl,
  bc, bison, flex, perl, cpio, gcc/LLVM.
- Ядро собирается с `ARCH=arm64 LLVM=1` (clang и lld); эталонные бинарники
  собраны clang 18.1.3 / lld 18.1.3. Новые LLVM меняют build id/метку
  времени, но не логику.
- `tools/avbtool.py` включён (заголовок лицензии AOSP Apache-2.0/MIT сохранён)
  и требует только Python 3. `tools/repack_boot.py` и `verify_boot_image.py`
  самодостаточны на Python 3.
- Для первой прошивки нужны разблокированный загрузчик и проверенная копия
  `/dev/sda24`; из работающего Arch используйте `scripts/flash-recovery.sh`, из
  Download mode — `samloader`/Heimdall/Odin только для раздела `recovery`.
- Не прошивайте эти образы в `boot` (`/dev/sda23`); цель — `recovery`
  (`/dev/sda24`, 82694144 байт).

### 3.2 Ядро и DTB

```sh
scripts/build-kernel.sh
# исходный конфиг без binfmt:
KERNEL_CONFIG=$PWD/kernel/configs/reference-final.config scripts/build-kernel.sh
```

Скрипт выполняет:

1. Использует `build/linux-omamobile.git` как bare-кэш; при отсутствии
   клонирует `https://github.com/derekross/linux-omamobile.git` и берёт коммит
   `4d235a595f28284e521f625c3dce6c3ff3927c71`.
2. Экспортирует коммит через `git archive` в `build/linux-src` без `.git`,
   чтобы `CONFIG_LOCALVERSION_AUTO=y` не добавил `-g<sha>` и release/путь
   модулей остались `7.3.0-rc6-omamobile-push1`.
3. Применяет `kernel/patches/0001-r8q-reference-kernel.patch`,
   `0002-r8q-iris-display-delay.patch` (V4L2 display-delay контролы и HFI
   output-order для `qcom-iris`) и `0003-r8q-max77705-usbc-pd-role-fix.patch`
   (исправление битовых полей CC_STATUS0, power/data ролей, обработки
   PR_SWAP/DR_SWAP/VDM/PD и лимита 9 В/2 А PDO).
4. Копирует выбранный конфиг (по умолчанию `kernel/configs/binfmt-20261217.config`
   или `KERNEL_CONFIG=.../reference-final.config`) в
   `build/kernel-out/.config` и запускает `olddefconfig`. При
   `USE_FRAGMENTS=1` конфиг пересобирается из `defconfig` и фрагментов
   `omamobile.config`, `r8q.config`, `r8q-local.config`.
5. Собирает `Image qcom/sm8250-samsung-r8q.dtb modules`, проверяет release,
   ставит stripped-модули в staging и упаковывает
   `build/kernel-out/modules-7.3.0-rc6-omamobile-push1.tar.zst`.

Текущий конфиг отличается от `reference-final.config` включением
`CONFIG_BINFMT_MISC=y` и удалением двух устаревших символов Kconfig
(`GOODIX_GW9558`, `EXTCON_MAX77705`), которые и так убирает `olddefconfig`.
В репозитории лежит точное текущее ядро внутри загрузочного образа (`Image`
SHA-256 `226a8559...`); новая сборка может отличаться build id/меткой времени.
Два поздних DP/atomic изменения `msm` существуют только в проверенном
бинарнике `msm.ko` (`2ea0bb54...`) в пакете модулей; остальные 1819 модулей
воспроизводятся из отслеживаемых патчей (с точностью до метаданных сборки).
`msm.ko` остаётся на штатных 587 МГц (670 МГц нестабилен под смешанной
GL+Vulkan-нагрузкой; `r8q_no_ppt` вызывал SMMU `ttbr0=0` и не используется).

### 3.3 ABL-совместимые загрузочные образы и ramdisk

Текущий binfmt + auto-repair образ (эквивалентен текущему ядру и ramdisk):

```sh
scripts/gen-avb-key.sh
BOOT_RAMDISK=boot/ramdisk-auto.cpio.gz scripts/build-bootimg.sh \
    build/kernel-out/Image build/kernel-out/sm8250-samsung-r8q.dtb build/recovery-binfmt.img
python3 tools/verify_boot_image.py --image build/recovery-binfmt.img --allow-other-kernel
```

Резервный эталонный образ (простой reference ramdisk, старый конфиг):

```sh
KERNEL_CONFIG=$PWD/kernel/configs/reference-final.config scripts/build-kernel.sh
scripts/build-bootimg.sh build/kernel-out/Image build/kernel-out/sm8250-samsung-r8q.dtb build/recovery-ref.img
python3 tools/verify_boot_image.py --image build/recovery-ref.img --allow-other-kernel
```

`tools/repack_boot.py` берёт все поля заголовка из шаблона
(`artifacts/recovery-omamobile-stable-all-final.img`) и сохраняет всё, кроме
размеров секций и id образа: page size 4096, header 1660, адреса
`0x8000`/`0x01000000`/`0x100`/`0x01F00000`, OS version `536871338`
(`0x200001AA`), точный cmdline
`console=tty0 console=ttyGS0 consoleblank=0 clk_ignore_unused pd_ignore_unused panic=10 softlockup_panic=1 rdinit=/init efi=noruntime`,
раздел `recovery`, `82694144` байт, AVB `SHA256_RSA4096`, rollback index
`1796083200`, salt `c87c8f874194bd7fde350e71426ac253760df3146460905df3fc630afc2a0322`,
fingerprint recovery. Секции выровнены по 4096 байт: header, kernel, ramdisk,
DTB, затем AVB-футер. Значение `AVB original image size` равно сумме
выровненных секций: `48758784` для текущего binfmt-образа и `47120384` для
резервного. Разблокированный ABL принимает любой RSA-4096 ключ; исходный
ключ утерян и в репозиторий не входит, поэтому свежий `keys/`-ключ даёт тот же
неподписанный префикс и другую подпись футера.

Отслеживаемые ramdisk:

- `boot/ramdisk.cpio.gz` (1051849 байт, `3f00910b...`, исходник `boot/init`
  `7749e354...`) — эталонный stable switch_root init с BusyBox: находит GPT
  `userdata`, монтирует ext4, запускает systemd, при ошибке поднимает NCM и
  telnet.
- `boot/ramdisk-auto.cpio.gz` (2556916 байт, `4e99515c...`, исходник
  `boot/auto_init` `73b8d8fa...`) — текущий обычный boot ramdisk внутри
  `recovery-omamobile-binfmt-20261217.img`; добавляет `/usr/bin/e2fsck` и
  библиотеки, создаёт `/tmp` и `/mnt/esp`, проверяет superblock `state` по
  смещению `1082` (`1` clean) и `feature_incompat` по смещению `1120` (бит
  recover `4`), запускает `e2fsck -p`, при необходимости `e2fsck -f -y`, только
  если ФС грязная, пишет лог в `/tmp/auto-fsck.log` и best-effort в ESP
  `/logs/auto-fsck.txt`, затем монтирует и делает switch_root в systemd.
- `boot/ramdisk-rescue.cpio.gz` (2716877 байт, `310315cc...`, исходник
  `boot/rescue_init` `b5f5ca3a...`) — offline rescue: проходы `e2fsck -f -y`,
  fallback `debugfs rmdir` для устаревшего каталога кэша mesa,
  `tune2fs -O has_journal -J size=64`, финальный fsck, запись
  `/root/rescue-fsck.log`, проверка SHA-256 `/root/recovery-auto-20261216.img`
  `0865fa91...` (FIXED2 auto image), восстановление его в `/dev/sda24`, sync и
  reboot; при ошибке поднимает NCM/telnet. Для rescue с текущим binfmt-образом
  скопируйте его в `/root/recovery-auto-20261216.img` и замените встроенный
  SHA-256 в `rescue_init` перед пересборкой ramdisk.

### 3.4 Rootfs, пакеты, модули, прошивка и VA-API

С хоста:

```sh
scripts/install-rootfs.sh /dev/sdX ArchLinuxARM-aarch64-latest.tar.gz /mnt/r8qroot --yes
```

Скрипт форматирует целевой раздел в ext4 с журналом и меткой `arch-r8q`,
распаковывает Arch Linux ARM aarch64, копирует `rootfs/`, переименовывает
`alarm` в `coshick` uid/gid 1000, создаёт `/home/alarm -> coshick`, hostname
`s20fe`, swapfile и включает эталонные юниты. Задайте `ROOT_PASSWORD` вместо
временного `root`; смените пароль после первого входа. Если `userdata` доступен
только изнутри LineageOS Recovery, инструкция по первой установке использует
`scripts/bootstrap-rootfs.sh` на смонтированном целевом rootfs — см.
[`INSTALL.ru.md`](INSTALL.ru.md) §6.

Внутри целевой ФС (arch-chroot с qemu-user или после первого входа по SSH):

```sh
pacman -Syu
pacman -S --needed - < rootfs/packages-explicit.txt
localedef -i ru_RU -f UTF-8 ru_RU.UTF-8
tar --zstd -xpf artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst -C /lib/modules/
depmod -a 7.3.0-rc6-omamobile-push1
scripts/verify-firmware.sh /lib/firmware/qcom/sm8250/samsung/r8q
```

Проприетарные `.mbn` (adsp/cdsp/slpi/venus/a650_zap) копируются со своего
устройства/стоковой прошивки по `firmware/README.md`; в репозиторий они не
входят. `rootfs/usr/lib/dri/vpu_drv_video.so` — GPLv2 VA-API драйвер из
`third_party/iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz`; вместе с ним
оверлей ставит `rootfs/etc/modprobe.d/99-qcom-iris.conf` (`cached_capture=1`) и
`rootfs/etc/udev/rules.d/99-qcom-iris-dmaheap.rules`. Переменные для проверки
VA-API: `LIBVA_DRIVER_NAME=vpu VPU_PLATFORM=qcom-iris`.

Файлы оверлея описаны в `rootfs/README.md`; в `desktop/` лежат сторонние архивы
end-4 dots/Bibata, уже отражённые в отслеживаемых конфигах. Не добавляйте в
публичный репозиторий пароли Wi-Fi, VPN-конфиги, SSH-ключи, профили браузеров
и API-токены; Wi-Fi-профиль в репозитории — обезличенный пример.

### 3.5 Установка, прошивка и восстановление

1. Сделайте резервную копию текущего `/dev/sda24` (на эталоне это
   `/root/sda24-backup-*.img`) и проверьте SHA-256.
2. Проверьте `artifacts/recovery-omamobile-binfmt-20261217.img` SHA-256
   `5b2ad5b9...4622` (и держите резервный `...stable-all-final.img`
   `b2627dbd...fb0a4`).
3. Установите rootfs, пакет модулей, пакеты и прошивку по §3.4. Без подходящих
   модулей дисплей останется только на simpledrm/чёрном экране.
4. Из работающего Arch: `scripts/flash-recovery.sh IMAGE /dev/sda24 --yes`.
   Из Download mode (`04e8:685d`, `SM8250`): `samloader flash -p RECOVERY IMAGE`
   (или Heimdall/Odin), писать только раздел recovery. Если handshake падает с
   `ODIN`/`Transfer timed out`, заново войдите в Download mode/переподключите
   USB (на чистом повторном входе samloader 3.0.0 detect/PIT/flash работал;
   прямой libusb требует `libusb_clear_halt` на EP `0x01`/`0x81` после старых
   неудачных попыток). Учтите, что `samloader print-pit`/`dump-pit` перезагружают
   устройство без `--no-reboot`. После прошивки перезагрузите телефон.
5. Первая загрузка: auto-repair init проверяет dirty ext4, при необходимости
   запускает e2fsck, монтирует `userdata` и делает switch_root в systemd.
   NetworkManager предпочитает Ethernet дока (metric 100), резерв Wi-Fi `.170`
   (metric 600), USB NCM гаджет `172.16.42.1/24`. Проверьте: `uname -r`,
   `cat /proc/cmdline`, `modinfo msm`, `/proc/sys/fs/binfmt_misc/status`
   (`enabled`), `systemctl --failed`, `dmesg | grep -E "EXT4-fs error|gpu fault"`.
6. При повреждении/грязной rootfs после сбоя питания обычный init сам запускает
   `e2fsck` и пишет в ESP `logs/auto-fsck.txt`; при тяжёлом повреждении
   используйте rescue ramdisk (offline fsck + журнал + восстановление auto
   образа + `/root/rescue-fsck.log`). Не используйте жёсткие сбросы как
   инструмент отладки.

## 4. Проверка

```sh
scripts/verify-reference.sh
```

Что проверяется:

- `sha256sum -c reference/SHA256SUMS` для патчей ядра (0001/0002/0003),
  конфигов, входов boot, инструментов, исходников и бинарника iris-vaapi, обоих
  загрузочных образов и пакета модулей;
- оба загрузочных образа: 82694144 байт, поля header Android boot v2, точный
  cmdline, раскладка/хэши секций, вычисленный AVB original image size
  (`47120384` / `48758784`), `recovery`, `SHA256_RSA4096`, rollback index,
  salt, fingerprint;
- пакет модулей: ровно 1820 `.ko`, `msm.ko` = `2ea0bb54...`, `qcom-iris.ko` =
  `6863c2d6...`, `max77705_usbc.ko` = `3d135a8c...`;
- целостность gzip всех трёх ramdisk, ключевые проверки в `auto_init` и
  `rescue_init`, `CONFIG_BINFMT_MISC=y`;
- `bash -n`, `sh -n`, компиляция Python-скриптов/инструментов.

Тест перепаковки со свежим ключом на текущем ядре, DTB и auto-repair ramdisk
дал побайтно первые `48758784` байт checked-in binfmt-образа и прошёл проверку
AVB-футера; отличались только байты открытого ключа/подписи. Проверено на
телефоне в последних проверенных загрузках: `/dev/sda24` SHA `5b2ad5b9...`,
`ext4_errs=0`, `/dev/sda36` clean с `has_journal`, `rescue-fsck.log` rc=0,
systemd failed=0, Bluetooth активен, Wi-Fi подключён, binfmt_misc enabled;
после фикса `max77705_usbc` v1 с доком и БП 45 Вт: Charging +976 мА, DP-1
1920x1080@144, 0 ошибок PD/DP/USB/xHCI/SMMU.

## 5. Состояние подсистем (эталонная система)

| Подсистема | Статус | Примечания |
| --- | --- | --- |
| Загрузка / накопитель | Работает | Штатный ABL orange, boot-образ в `sda24` (recovery), UFS LUN/GPT, ext4 `sda36` с журналом |
| Восстановление ext4 | Работает | Auto dirty-check + e2fsck в initramfs; журнал `has_journal`; offline rescue проверен rc=0; 0 `EXT4-fs error` |
| Возможности ядра | Работает | `7.3.0-rc6-omamobile-push1`, встроенный `CONFIG_BINFMT_MISC=y`, `/proc/sys/fs/binfmt_misc` смонтирован и enabled |
| DSI-дисплей | Работает | S6E3FC3 1080x2400@120, mainline `msm` DPU/DSI, яркость, blank/wake |
| DisplayPort | Работает | USB-C док, DP altmode через исправленный `max77705_usbc`; 1920x1080@144; авто-переключение DSI/DP с DMS-дебаунсом; не подключать клиентские USB-гаджеты (cdc_ncm) к хабу дока |
| GPU | Работает (штатные 587 МГц) | Adreno 650 `msm` + freedreno/turnip, Mesa 26.3.2, OpenGL 4.6/Vulkan 1.3; разгон 670 МГц не оставлен |
| CPU / питание | Работает | SM8250 8 ядер, `schedutil`, фикс RPMh TCS; юниты cpuidle; suspend отключён (s2idle ломает r8q) |
| Тач / кнопки / вибро | Работает | STM FTS5CU56A и Zinitix ZT7650, GPIO-кнопки, переназначение Volume-Up, MAX77693 haptic, фонарик |
| Батарея / зарядка | Работает | MAX77705 charger + max17042 gauge, bypass-зарядка, low-battery/UVLO guard; с доком и БП 45 Вт Charging +970..+976 мА, `ilim=2025000` |
| USB-C PD / роли | Работает | `max77705_usbc` фикс v1: правильные битовые поля CC_STATUS0 (CCPin/CCI/CCStat), power-роль sink/source отдельно от data-роли host/device, PR_SWAP/DR_SWAP/PS_RDY/SRC_CAP/VDM, PDO2 9 В/2 А -> лимит входа 2025 мА / заряд 3000 мА |
| Wi-Fi | Работает | QCA6390 PCIe `ath11k_pci` + MHI, NetworkManager, `wifi.powersave=3`, unmanaged только `usb0` |
| Bluetooth | Работает | QCA6390 UART `hci_uart`/`btqca`, постоянный public-адрес, BlueZ-агент, исправлены pairing/bonding; Bluetooth-гарнитура bonded |
| Ethernet в доке | Работает | Realtek RTL8153 `r8152` (`enu1u1`), DHCP metric 100 приоритетнее Wi-Fi; ARP flux suppression; 100 Мбит/с full duplex на USB2-хабе |
| USB-гаджет | Работает | NCM-гаджет `172.16.42.1/24` для SSH по USB; профиль `Redmi USB` резервирует `enu1u4` как non-default `172.16.42.2/24` |
| Аудио | Работает | Прошивки ADSP/CDSP/SLPI, UCM2 `SamsungGalaxyS2`, PipeWire/WirePlumber, динамик/разговорный/гарнитура/микрофон; backport qdsp6 7.3.5 |
| Видеокодеки (Venus/Iris) | Работают | `qcom-iris` delayfix + `vpu_drv_video.so` dumbfix; H.264 VA-API bit-exact 896x480, YouTube 60fps H.264 через VAAPI, 0 GPU fault; HEVC/VP9 в драйвере есть, но Zen prefs отключают VP9/WebM/AV1 |
| Камера | Частично | CAMSS + `hi847`/`s5k3l6xx` probe, только V4L2 topology/compliance; полного стека камеры/libcamera-портала нет |
| Отпечаток / NFC / сенсоры | Не включено | Рабочего userspace-стека в эталонном образе нет |
| RTC | Частично | Аппаратный RTC только для чтения/1970; `r8q-clock-restore` + NTP-таймер; `allow-set-time` удалён, чтобы убрать SPMI-спам |
| Suspend / idle | Отключено намеренно | s2idle жёстко сбрасывает SM8250; в `hypridle.conf` нет автоматических lock/DPMS/suspend |

## 6. Заметки по эталонной конфигурации

- **Auto-repair ext4**: `auto_init` (в текущем boot image) проверяет state и
  recover-бит superblock до монтирования и запускает `e2fsck` только при
  грязной ФС, логируя в ESP `logs/auto-fsck.txt`; rescue init выполняет offline
  fsck+journal и пишет `/root/rescue-fsck.log`. Держите журнал включённым
  (`has_journal`); не форматируйте и не монтируйте rootfs rw во время fsck.
- **Видео/VA-API**: `qcom-iris.ko` delayfix добавляет display-delay контролы и
  output-order; `vpu_drv_video.so` содержит dumb-buffer поверхности и обрезку
  4096-байтного V4L2 sizeimage padding (фикс пропуска кадров 896x480).
  `99-qcom-iris.conf` включает `cached_capture=1`; `99-qcom-iris-dmaheap.rules`
  делает `/dev/dma_heap/system` режим 0666. Zen profile/prefs используют VA-API
  + ffvpx-hw; VP9/WebM/AV1 отключены в эталонных prefs, т.к. проверенный
  надёжный путь — H.264 VA-API.
- **Восстановление GPU**: `/etc/udev/rules.d/80-r8q-gpu.rules` намеренно не
  закрепляет `3d00000.gpu`/`3d6a000.gmu` в `power/control=on`: для схлопывания
  CX GDSC при `a6xx_recover` нужен runtime suspend всех голосующих. Скрипт
  `r8q-gpu-minfreq.sh` выставляет `power/control=auto` и потолок 587 МГц; 670
  МГц не поставляется.
- **Дисплей**: DP 144 Гц в правилах Hyprland (`DP-1` 1920x1080@144, DSI-1
  1080x2400@120 scale 2.4); `dp-auto-dsi.py` отключает DSI при внешнем DP и не
  будит DSI/bypass при DPMS-off. Не убирайте DMS-дебаунс.
- **Сеть**: NetworkManager управляет `en*`/`eth*` и Wi-Fi; unmanaged только
  `usb0`. `Dock Ethernet` DHCP metric 100; Wi-Fi статический `.170` metric 600;
  `Redmi USB` manual `172.16.42.2/24`, never-default, IPv6 off;
  `90-r8q-arp-flux.conf` (`arp_ignore=1`, `arp_announce=2`) обязателен при
  общей подсети.
- **Bluetooth**: `main.conf` задаёт AlwaysPairable/FastConnectable/
  JustWorksRepairing=always/Experimental/ReconnectAttempts=7/AutoEnable.
  `r8q-bt-config.sh` пишет постоянный public-адрес в
  `/var/lib/omamobile/bt-public-addr`, включает hci0, connectable/bondable;
  `r8q-bt-agent.py` автоматически доверяет новым спариваниям.
- **Аудио**: UCM2 направляет MultiMedia1 в PRIMARY_TDM_RX_0 и два CS35L41;
  VA DMIC MUX0/VA_DEC0 обслуживают внутренний микрофон. Нужны проприетарные
  `adsp.mbn`, `cdsp.mbn`, `slpi.mbn` в `/lib/firmware/qcom/sm8250/samsung/r8q/`.
- **Питание / USB-C PD**: MAX77705 charger даёт bypass-зарядку и OTG VBUS;
  `r8q-bypass-ctl` управляет bypass; статус показывает Discharging без VBUS и
  Not charging в bypass. Модуль `max77705_usbc` с фиксом v1 должен оставаться
  загруженным: он исправляет битовые поля CC_STATUS0 и PD/role-обмен, чтобы
  БП дока 45 Вт выбирал PDO2 9 В/2 А, заряд оставался положительным, а DP
  altmode переживал PR_SWAP/DR_SWAP.
- **Хаб дока с USB-гаджетами**: не подключайте клиентский USB-гаджет
  (`cdc_ncm`, например телефонный USB-тетеринг) к хабу дока USB-C при активном
  DP: шторм подключений/переподключений дестабилизирует хаб дока и вызывает
  сбой начального link training DP. Используйте LAN/Wi-Fi для вспомогательных
  устройств, подключённых к доку.
- **Клавиатура/ввод**: Hyprland использует `us,ru` с `grp:alt_shift_toggle`,
  чувствительность указателя `-0.850`; терминал не автозапускается; в
  `hypridle.conf` нет idle lock/DPMS/suspend; ручная блокировка `Super+L` через
  Quickshell.

## 7. Известные ограничения

- Разгон GPU 670 МГц не оставлен: экземпляр имеет speedbin fuse 0, нестабилен
  под смешанной OpenGL+Vulkan-нагрузкой даже с Mesa 26.3.2; штатные 587 МГц
  прошли 4/4 стресс-прогона. Редкие GPU-сбои при экстремальной смешанной
  GL+Vulkan-нагрузке всё ещё возможны; при `power/control=auto` восстановление
  ядра проходит, Hyprland остаётся жив (GPU-клиент может сообщить о потере
  устройства).
- Встроенные WebKit-страницы под XWayland в отдельных приложениях могут
  уходить в программный рендер; основной UI RustCord использует аппаратный
  OpenGL на `FD650`.
- Работа USB-C PD/DP зависит от `max77705_usbc` фикса v1: старый модуль
  неверно читал CC_STATUS0 и сбрасывал DP/PD-состояние при PR_SWAP (наблюдались
  отрицательный заряд и сбои link training DP). Кроме того, подключение
  клиентского USB-гаджета (`cdc_ncm`) к хабу дока вызывает сбросы хаба и может
  сорвать начальный link training DP; используйте LAN/Wi-Fi для вспомогательных
  устройств.
- VA-API проверен побитно для H.264 896x480 и YouTube 60fps H.264; поддержка
  HEVC/VP9 в драйвере есть, но эталонные Zen prefs отключают VP9/WebM/AV1 и
  используют VA-API/ffvpx-hw для H.264. При старте/переключении качества
  YouTube возможны предупреждения DOM Decode error, воспроизведение идёт.
- Захват камеры/камера в браузере, отпечаток, NFC и полный стек сенсоров не
  входят в эталон; заявлены только проверенные пути probe/аудио/дисплей/сеть/
  BT/кодеки.
- Аппаратный RTC не пишется; время опирается на сохранённую метку + NTP. Не
  добавляйте `allow-set-time` в DTS.
- Rescue init в репозитории содержит SHA-256 проверенного FIXED2 auto-образа
  (`0865fa91...`); чтобы rescue восстанавливал текущий binfmt-образ, замените
  встроенный SHA, как описано в `boot/README.md` (FIXED2 образ отдельно не
  поставляется, в репозитории только его ramdisk/init и текущий binfmt-образ).
- Проприетарная прошивка и ключи подписи не распространяются; см.
  `firmware/README.md`. Исходный эталонный AVB-ключ утерян; локальные ключи в
  `keys/` дают валидный футер при тех же байтах загрузочной части.

## 8. Диагностика

| Симптом | Что проверить |
| --- | --- |
| ABL отклоняет образ / нет загрузки | Проверить SHA-256, размер 82694144, цель `/dev/sda24` (`recovery`), header/cmdline через `tools/verify_boot_image.py`; запустить `scripts/verify-reference.sh`; не `sda23` |
| Критический Download Mode / залито неправильное ядро | Download Mode восстановим: заново войти в него и прошить полный сток SM-G780G по [`INSTALL.ru.md`](INSTALL.ru.md) §11.4 (или залить только проверенный образ в `RECOVERY`); никогда не пишите 82-МБ образ в `boot`/`sda23` |
| Чёрный экран после загрузки | Проверить, что пакет модулей распакован в `/lib/modules/7.3.0-rc6-omamobile-push1`, выполнен `depmod`, загружен `msm.ko`; без модулей остаётся simpledrm |
| Таймаут handshake в Download mode | Чистый повторный вход/переподключение USB; `samloader detect` DVIF должен отвечать; `print-pit`/`dump-pit` перезагружают без `--no-reboot`; прямой libusb делает `clear_halt` на EP `0x01`/`0x81`; прошивать только RECOVERY |
| Повреждение/грязная ext4 | Обычный auto-repair init запускает `e2fsck` при dirty и пишет в ESP `logs/auto-fsck.txt`; при тяжёлом случае — rescue ramdisk offline fsck+journal+restore и `/root/rescue-fsck.log`; не делать жёсткий сброс во время починки |
| Нет звука / DSP | Проверить `adsp.mbn`/`cdsp.mbn`/`slpi.mbn` в нижнем регистре в `samsung/r8q/`; `scripts/verify-firmware.sh`; состояния `remoteproc` |
| Нет Wi-Fi | `nmcli device status`; в unmanaged только `usb0`; `wlan0` на `ath11k_pci`; профиль из примера; `rfkill` |
| Ethernet не используется | `nmcli device status`; `enu1u1` connected через `Dock Ethernet`, default route metric 100, ARP sysctl; линк 100 Мбит/с на USB2-пути |
| Bluetooth не спаривается | `systemctl status bluetooth r8q-bt-config r8q-bt-agent`; `btmgmt info` powered connectable bondable; есть `/var/lib/omamobile/bt-public-addr` |
| GPU fault / падение рабочего стола | Не закреплять `3d00000.gpu`/`3d6a000.gmu` в `power/control=on`; держать `power/control=auto`, штатный `msm.ko` 587 МГц, Mesa 26.3.2 |
| Отрицательный заряд дока / сбой init DP | Проверить загруженный `max77705_usbc.ko` `3d135a8c...`, `dmesg \| grep max77705-usbc` должен показывать SRCCAP PDO2 9 В/2110 мА, PS_RDY, DR_SWAP, VDM DP configure; убрать клиентский USB-гаджет из хаба дока и использовать LAN/Wi-Fi |
| Нет VA-API / неверные цвета | Проверить `qcom-iris.ko` `6863c2d6...`, `/usr/lib/dri/vpu_drv_video.so` `3e1f46c4...`, `99-qcom-iris.conf` `cached_capture=1`, udev-правило dma_heap; `LIBVA_DRIVER_NAME=vpu VPU_PLATFORM=qcom-iris vainfo` |
| Нет binfmt_misc | Проверить встроенный `CONFIG_BINFMT_MISC=y`, `/proc/sys/fs/binfmt_misc/status` = enabled; mount/automount units активны |
| Неверное время | `r8q-clock-restore` и `moscow-time-sync.timer`; аппаратный RTC только для чтения |

## 9. Апстрим и лицензии

- База ядра и omamobile bring-up: `derekross/linux-omamobile`,
  `derekross/omamobile`, коммит `4d235a595f28284e521f625c3dce6c3ff3927c71` и
  конфиги r8q. Ядро и производные патчи — GPL-2.0.
- `iris-vaapi` / `vpu-vaapi` (VA-API драйвер) — GPLv2, апстрим
  `https://github.com/CFM880/iris-vaapi`; изменённый снимок исходников в
  `third_party/iris-vaapi/`, бинарник в `rootfs/usr/lib/dri/`.
- `tools/avbtool.py` — инструмент AOSP AVB (заголовок Apache-2.0/MIT сохранён).
- Архивы dotfiles и курсора Bibata — сторонние материалы, см. их лицензии в
  архивах. Лицензия репозитория — GPL-3.0 для оригинальных скриптов, документации,
  патчей, оверлея и GPL-совместимых дополнений.
- Эталонные проверки выполнены на SM-G780G (r8q) со штатным ABL, Mesa 26.3.2 и
  включёнными в репозиторий артефактами. Перед командами прошивки/форматирования
  проверьте их вручную; репозиторий сам ничего не загружает и не изменяет
  устройство.

## 10. Стоковая прошивка и точные команды samloader для SM-G780G / SER

Эталонная заводская прошивка была скачана напрямую из Samsung FUS через
`samloader 2.2.0` (в репозитории и Релизах она не зеркалируется):
`G780GXXU3CVC2` / `G780GOXM3CVC1` (`G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2`),
регион `SER` (Россия), Android 12, архив `G780GXXU3CVC2_SER.zip`
(6 901 412 814 байт). Зеркала для браузера:
[SamMobile SM-G780G / SER](https://www.sammobile.com/samsung/galaxy-s20-fe/firmware/SM-G780G/SER/)
и [SamFrew SM-G780G](https://samfrew.com/model/SM-G780G/) — выбирайте сборку
`G780GXXU3CVC2` / `G780GOXM3CVC1`. Используйте только прошивку **SM-G780G**.

```sh
# Проверить доступные версии и скачать точную проверенную прошивку из Samsung FUS
samloader check-update --model SM-G780G --region SER --all
samloader download \
  --model SM-G780G --region SER \
  --version "G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2" \
  -o G780GXXU3CVC2_SER.zip

# Распаковать пять файлов .tar.md5 (BL, AP, CP, CSC, HOME_CSC)
mkdir -p stock_CVC2 && unzip -o G780GXXU3CVC2_SER.zip -d stock_CVC2
cd stock_CVC2

# Проверить MD5 перед прошивкой
samloader verify-md5 \
  BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

Полная прошивка стока из Download Mode через `samloader 2.2.0` (все четыре слота;
`CSC_*` стирает `userdata`, `HOME_CSC_*` сохраняет данные). Сначала очистите
постоянный BCB в `misc`, как описано в [`INSTALL.ru.md`](INSTALL.ru.md) §11.4:

```sh
samloader flash --wait \
  -b BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -a AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  -c CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -s CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

На эталонном телефоне полная прошивка стока была проверена через `odin4` теми же
четырьмя файлами:

```sh
DEV=$(odin4 -l 2>/dev/null | head -n 1); echo "$DEV"
odin4 -b BL_...tar.md5 -a AP_...tar.md5 -c CP_...tar.md5 -s CSC_...tar.md5 -d "$DEV"
```

Если `samloader` не проходит USB handshake в Download Mode — заново войдите в
Download Mode и повторите, либо добавьте `--usb-backend vcom` после `flash`.
Аварийные шаги при неправильном ядре / критическом Download Mode — в
[`INSTALL.ru.md`](INSTALL.ru.md) §11.4.

## 11. Благодарности

- [sitsirK/r8q-arch](https://github.com/sitsirK/r8q-arch) — r8q bring-up Arch
  Linux ARM, DTS/конфиги и наработки по initramfs/установщику, на которых
  основан этот проект.
- [derekross/omamobile](https://github.com/derekross/omamobile) и
  [derekross/linux-omamobile](https://github.com/derekross/linux-omamobile) —
  конфигурация устройства omamobile и база ядра Linux 7.3.0-rc6 omamobile
  (`4d235a595f28284e521f625c3dce6c3ff3927c71`).
- [CFM880/iris-vaapi](https://github.com/CFM880/iris-vaapi) — исходники
  GPLv2 VA-API драйвера.
- Апстрим-проекты: Linux kernel, Arch Linux ARM, Mesa/freedreno, BlueZ,
  PipeWire, NetworkManager, Hyprland, Quickshell / end-4 `dots-hyprland` и
  LineageOS Recovery (используется только как временный root-ADB bootstrap).
- [Arch Linux](https://archlinux.org/) — эмблема проекта использует
  официальный логотип Arch Linux из [Arch artwork](https://archlinux.org/artwork/)
  (см. [`assets/README.md`](assets/README.md)).

## 12. Отказ от ответственности

Это неофициальный общественный проект. Он не связан с Samsung Electronics,
Qualcomm, Google, Arch Linux, LineageOS или авторами апстрима, не одобрен и не
спонсируется ими; все товарные знаки принадлежат их владельцам. Разблокировка
загрузчика, прошивка кастомных образов или `vbmeta`, форматирование `userdata`
и изменение разделов могут снять Knox, лишить гарантии, стереть все данные и
превратить устройство в кирпич. Всё предоставляется «КАК ЕСТЬ», без каких-либо
гарантий, на условиях GPL-3.0. Проприетарная прошивка, ключи подписи и личные
данные в репозиторий не входят. Вы действуете на свой страх и риск и только с
прошивками/образами для **SM-G780G (r8q)**.
