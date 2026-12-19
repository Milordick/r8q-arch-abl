<p align="center">
  <img src="assets/logo.svg" width="112" height="112" alt="r8q-arch-abl logo">
</p>

<h1 align="center">r8q-arch-abl</h1>

<p align="center">
  <b>Arch Linux ARM on Samsung Galaxy S20 FE 5G (r8q) — booted directly by stock Samsung ABL</b>
</p>

<p align="center">
  <a href="README.ru.md"><img src="https://img.shields.io/badge/%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-%D0%A7%D0%B8%D1%82%D0%B0%D1%82%D1%8C_README-1f6feb?style=for-the-badge&logo=readme&logoColor=white" alt="Читать README на русском"></a>
  <a href="INSTALL.md"><img src="https://img.shields.io/badge/Install-guide-238636?style=for-the-badge&logo=gitbook&logoColor=white" alt="First-time installation guide"></a>
  <a href="https://github.com/Milordick/r8q-arch-abl/releases"><img src="https://img.shields.io/badge/Releases-6e40c9?style=for-the-badge&logo=github&logoColor=white" alt="Releases"></a>
</p>

<p align="center"><sub><b>English</b> · <a href="README.ru.md">Русский</a></sub></p>

<p align="center">
  <img src="assets/cards/device.svg" width="360" alt="Device: Galaxy S20 FE 5G — SM-G780G, r8q, SM8250">
  <img src="assets/cards/boot.svg" width="360" alt="Boot chain: stock Samsung ABL — recovery /dev/sda24, BCB misc">
  <br>
  <img src="assets/cards/kernel.svg" width="360" alt="Kernel: Linux 7.3.0-rc6 omamobile-push1 with binfmt_misc">
  <img src="assets/cards/rootfs.svg" width="360" alt="Root filesystem: Arch Linux ARM — journaled ext4 with automatic e2fsck">
  <br>
  <img src="assets/cards/display.svg" width="360" alt="Display and GPU: DSI 120 Hz, DisplayPort 144 Hz, Adreno 650, Mesa 26.3.2">
  <img src="assets/cards/usbc.svg" width="360" alt="USB-C and Power Delivery: MAX77705 role fix — dock charging and DisplayPort Alt Mode">
</p>

Arch Linux ARM reference build for the Samsung Galaxy S20 FE 5G (SM-G780G,
codename r8q, SM8250), booted by the stock Samsung ABL from the recovery
partition (`/dev/sda24`) with a mainline Linux 7.3.0-rc6 omamobile kernel.
Mu-Silicium / UEFI is not used.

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
| Device | Samsung Galaxy S20 FE 5G, SM-G780G, r8q, SM8250 |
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
