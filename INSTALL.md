# First-time installation: stock SM-G780G (r8q) with LineageOS Recovery

This is the complete first-time procedure for a **Samsung Galaxy S20 FE 4G
SM-G780G (r8q, SM8250)** that is still on stock Android: unlock the bootloader,
use **LineageOS Recovery** as a temporary root-ADB bootstrap, install Arch Linux
ARM onto `userdata` (`/dev/sda36`), flash the Arch boot image to `recovery`
(`/dev/sda24`), and boot it directly with the stock Samsung ABL.

Reference stock firmware: `G780GXXU3CVC2` / `G780GOXM3CVC1` (Android 12, One UI
4.1). Reference kernel: `7.3.0-rc6-omamobile-push1`. Russian version:
[`INSTALL.ru.md`](INSTALL.ru.md).

```text
stock ABL -> /dev/sda24 (recovery partition, Arch boot image)
          -> kernel + ramdisk -> mount /dev/sda36 (userdata, ext4) -> systemd
```

`/dev/sda13` (`misc`) holds the Android BCB command `boot-recovery`, so stock
ABL always boots `recovery` (`sda24`) instead of `boot` (`sda23`). LineageOS
Recovery is only a temporary tool to get a root shell over ADB; it is replaced
by our Arch image before the first Arch boot.

## 1. Requirements, risks and warnings

Read this list before touching the phone:

- **Data loss:** formatting `userdata` (`/dev/sda36`) erases Android, all apps,
  photos and internal storage. Unlocking the bootloader also wipes the phone.
  Back up everything you need first.
- **Model check:** this guide is only for **SM-G780G / r8q**, the
  **Galaxy S20 FE 4G** (LTE, Snapdragon 865, no 5G modem). Do not flash these
  files to SM-G780F (Exynos), Galaxy S20 FE 5G models (SM-G781B / SM-G781U /
  etc.) or any other model.
- **Never flash these images to `boot` (`/dev/sda23`, 64 MiB).** The Arch boot
  image is 82,694,144 bytes and belongs only on `recovery` (`/dev/sda24`).
  Flashing it to `boot` bricks the boot path and forces Download Mode.
- **Bootloader:** must be unlocked (`ro.boot.flash.locked=0`,
  `ro.boot.vbmeta.device_state=unlocked`). Unlocking trips Knox permanently;
  Samsung Pay/Pass/Secure Folder will not work again.
- **Backup path:** keep the matching stock firmware AP/BL/CP/CSC files on your
  PC. They are your way back to Android if anything goes wrong.
- **Void warranty / risk:** custom boot images and modified `vbmeta` are
  detected by Samsung; you proceed at your own risk.
- **Never commit** private AVB keys, proprietary `.mbn` firmware, backups,
  personal data or Wi-Fi/VPN credentials to a public repository.
- **Host:** Linux PC with `adb`, `python3`, `openssl`, `tar`, `gzip`, `zstd`,
  `sha256sum`, an `adb`-capable USB cable, and `samloader` (or a Samsung
  flasher such as Odin4/Heimdall). Phone battery at least 50%.

## 2. Files and checksums

All host commands below run from the repository root.

```sh
git clone https://github.com/Milordick/r8q-arch-abl.git r8q-arch-abl
cd r8q-arch-abl
```

The repository and Release artifacts are published under
[Releases](https://github.com/Milordick/r8q-arch-abl/releases) and tracked in
`artifacts/`:

| File | Size (bytes) | SHA-256 |
| --- | ---: | --- |
| `artifacts/recovery-omamobile-binfmt-20261217.img` | 82694144 | `5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422` |
| `artifacts/recovery-omamobile-stable-all-final.img` (fallback) | 82694144 | `b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4` |
| `artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst` | 19256284 | `910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd` |

External files downloaded during installation:

```sh
mkdir -p lineage_r8q

# Tested LineageOS 24.0 r8q recovery (nightly 2026-12-12)
curl -L -o lineage_r8q/recovery.img \
  https://mirrorbits.lineageos.org/full/r8q/20261212/recovery.img
curl -L -o lineage_r8q/vbmeta.img \
  https://mirrorbits.lineageos.org/full/r8q/20261212/vbmeta.img

# Arch Linux ARM aarch64 base rootfs
curl -L -o ArchLinuxARM-aarch64-latest.tar.gz \
  https://archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
```

| File | Size (bytes) | SHA-256 (tested files) |
| --- | ---: | --- |
| `lineage_r8q/recovery.img` | 82694144 | `5a35be4a864eacfb9709d4f924076b726f18e4c8cb910cc4677bbfc59ac772dc` |
| `lineage_r8q/vbmeta.img` | 8192 | `663e4e744406359d4fe5fb39b60aee79c2d07874d56e5786ff3c2879cfff2706` |
| `ArchLinuxARM-aarch64-latest.tar.gz` | 829367415 | `42a4eeaa038994ffd31fa173256ef2f0ef511358eeb41b9ea1f8626391b9b319` |

`ArchLinuxARM-aarch64-latest.tar.gz` is rebuilt periodically upstream; the
hash above is the tarball tested on the reference unit (2026-12-14). Any newer
snapshot with the same layout should also work. If the tested LineageOS nightly
has been removed from the mirror, use another LineageOS 24.0 `r8q` build for
Android 16/17 and fetch its `recovery.img` + `vbmeta.img`.

Verify everything before flashing:

```sh
sha256sum -c <<'EOF'
5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422  artifacts/recovery-omamobile-binfmt-20261217.img
b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4  artifacts/recovery-omamobile-stable-all-final.img
910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd  artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst
5a35be4a864eacfb9709d4f924076b726f18e4c8cb910cc4677bbfc59ac772dc  lineage_r8q/recovery.img
663e4e744406359d4fe5fb39b60aee79c2d07874d56e5786ff3c2879cfff2706  lineage_r8q/vbmeta.img
42a4eeaa038994ffd31fa173256ef2f0ef511358eeb41b9ea1f8626391b9b319  ArchLinuxARM-aarch64-latest.tar.gz
EOF
scripts/verify-reference.sh
```

**Proprietary firmware (not included):** copy `a650_zap.mbn`, `adsp.mbn`,
`cdsp.mbn`, `slpi.mbn`, `venus.mbn` from your own stock firmware/device into a
host directory `fw/`, and copy the six `.jsn` files from the repository overlay
into `fw/` so the complete set can be verified. Paths, expected SHA-256 hashes
and verification command are in [`firmware/README.md`](firmware/README.md) and
[`scripts/verify-firmware.sh`](scripts/verify-firmware.sh):

```sh
mkdir -p fw
# copy the 5 .mbn files from your stock r8q firmware into fw/
cp rootfs/usr/lib/firmware/qcom/sm8250/samsung/r8q/*.jsn fw/
scripts/verify-firmware.sh fw
ls -lh fw/
```

`verify-firmware.sh fw` must print `firmware verification: OK (fw)`.

## 3. Prepare the phone: unlock check and stock backup

1. Boot stock Android, enable **Developer options** -> **OEM unlocking**, and
   confirm the phone is already unlocked. From a host connected over ADB:

   ```sh
   adb devices
   adb shell getprop ro.boot.flash.locked          # must print 0
   adb shell getprop ro.boot.vbmeta.device_state   # must print unlocked
   adb shell getprop ro.boot.verifiedbootstate     # orange on unlocked stock
   ```

   If it is locked, unlock it with the standard Samsung procedure (OEM
   unlocking toggle -> power off -> hold **Vol-Up + Vol-Down**, connect USB,
   press **Vol-Up** to enter unlock mode, confirm the wipe). Unlocking wipes all
   data. Do not proceed with a locked bootloader.

2. Back up personal data from Android now (MTP, `adb pull /sdcard`, cloud).

3. Keep your matching **SM-G780G** stock firmware zip on the PC. From its AP
   tar extract and save `boot.img.lz4`, `recovery.img.lz4` and `vbmeta.img.lz4`
   as your stock restore set (exact filenames vary slightly by firmware build).
   Never use firmware for another model.

4. Reboot to **Download Mode**:

   ```sh
   adb reboot download
   ```

   If Android does not boot or is looping: hold **Vol-Down + Power** for 7-10
   seconds, and as soon as the screen goes black hold **Vol-Up + Vol-Down**
   while plugging in the USB cable; press **Vol-Up** at the warning screen.
   Check the USB device:

   ```sh
   lsusb | grep -E '04e8:685d|Samsung'
   ```

   `04e8:685d` is Download Mode on SM8250 Samsung devices. If it is absent,
   re-enter Download Mode with a fresh cable/port.

## 4. Flash LineageOS Recovery (temporary root-ADB bootstrap)

With the phone in Download Mode:

```sh
samloader flash --wait \
  -p RECOVERY lineage_r8q/recovery.img \
  -p VBMETA lineage_r8q/vbmeta.img
```

The tested `samloader` (2.2.0) invocation writes only `RECOVERY` and `VBMETA`. If you
use another Samsung flasher (Odin4/Heimdall), flash the same two files to the
same two partitions; do not flash a full firmware package here.

If `samloader` reports a handshake/timeout error: unplug the cable, re-enter
Download Mode cleanly, confirm `lsusb` shows `04e8:685d`, and retry. Avoid
starting multiple flashers in parallel. Note that `samloader print-pit` and
`dump-pit` reboot the phone unless `--no-reboot` is passed.

After the flash succeeds the phone reboots. **Immediately hold `Vol-Up + Power`**
until the LineageOS Recovery screen appears. If the phone boots stock Android
instead, stock Android may restore stock recovery over `sda24`; re-enter
recovery with the key combo or flash LineageOS recovery again.

In LineageOS Recovery (Volume Up/Down = move, Power = select):

1. Open `Advanced` -> `Enable ADB`.
2. On the host check root ADB access:

   ```sh
   adb devices
   # <serial>    recovery
   adb shell id
   # uid=0(root) gid=0(root) ...
   ```

If `adb devices` shows `unauthorized`, accept the prompt on the phone screen or
run `adb kill-server && adb devices` and enable ADB again.

## 5. Back up partitions from LineageOS Recovery ADB

You already flashed LineageOS recovery over stock `recovery` and `vbmeta`.
Back up the partitions we are about to touch or that are useful for rollback
(`misc`, stock `boot`):

```sh
mkdir -p backups/first-time
adb shell 'dd if=/dev/block/by-name/misc of=/tmp/misc-before.img bs=4M'
adb pull /tmp/misc-before.img backups/first-time/misc-before.img
adb shell 'dd if=/dev/block/by-name/boot of=/tmp/boot-stock.img bs=4M'
adb pull /tmp/boot-stock.img backups/first-time/boot-stock.img
adb shell 'sha256sum /tmp/misc-before.img /tmp/boot-stock.img /dev/block/by-name/misc /dev/block/by-name/boot'
adb shell 'rm -f /tmp/misc-before.img /tmp/boot-stock.img'
sha256sum backups/first-time/*.img
```

Keep `backups/first-time/` and your stock firmware AP/BL/CP/CSC files on the
PC. They are not part of the repository.

## 6. Install Arch Linux ARM onto `userdata` (`/dev/sda36`)

All commands in this section run while the phone is in LineageOS Recovery with
root ADB enabled. **This erases all Android data on `userdata`.**

### 6.1 Format `userdata` as journaled ext4

```sh
adb shell 'umount /data /mnt/rootfs 2>/dev/null || true'
adb shell 'mkfs.ext4 -F -L arch-r8q /dev/block/by-name/userdata'
adb shell 'tune2fs -l /dev/block/by-name/userdata | grep -E "Filesystem volume name|Filesystem features|Filesystem state"'
```

Expected: volume name `arch-r8q`, features include `has_journal` (and `extent`
etc. from e2fsprogs 1.47.x), state `clean`. Then mount it:

```sh
adb shell 'mkdir -p /mnt/rootfs && mount -t ext4 /dev/block/by-name/userdata /mnt/rootfs'
adb shell 'df -h /mnt/rootfs'
```

If mounting is refused by SELinux in your recovery build, run
`adb shell 'setenforce 0'` and retry; recovery should already be permissive.
As a last resort, see the initramfs telnet failure shell in §11.3.

### 6.2 Extract Arch Linux ARM base

`/tmp` in recovery is RAM-backed. Push, extract, and immediately delete the
tarball so it does not waste memory:

```sh
adb push ArchLinuxARM-aarch64-latest.tar.gz /tmp/arch.tar.gz
adb shell 'tar -xzf /tmp/arch.tar.gz -C /mnt/rootfs && rm -f /tmp/arch.tar.gz'
adb shell 'ls -l /mnt/rootfs/usr/lib/systemd/systemd /mnt/rootfs/etc/passwd /mnt/rootfs/home/alarm'
```

If toybox `tar -z` is unavailable in your recovery, use
`adb shell 'gzip -dc /tmp/arch.tar.gz | tar -xf - -C /mnt/rootfs'` instead.

### 6.3 Extract the repository overlay

Prepare an overlay tar on the host with root ownership. The bootstrap script in
§6.4 fixes ownership as well, so GNU tar `--owner/--group` is convenient but
not mandatory:

```sh
tar -C rootfs --owner=0 --group=0 --numeric-owner -cf /tmp/r8q-overlay.tar .
adb push /tmp/r8q-overlay.tar /tmp/r8q-overlay.tar
adb shell 'tar -xf /tmp/r8q-overlay.tar -C /mnt/rootfs && rm -f /tmp/r8q-overlay.tar'
```

This adds the r8q systemd units, Hyprland/Quickshell configs, NetworkManager
profiles, udev/modprobe/sysctl rules, UCM2 audio configs, local helper scripts,
the `.jsn` service registry files and `vpu_drv_video.so`.

### 6.4 Install matching kernel modules

The module bundle contains `lib/modules/7.3.0-rc6-omamobile-push1/` (1820 `.ko`
files, including the stock 587 MHz `msm.ko`, fixed `qcom-iris.ko` and fixed
`max77705_usbc.ko`, plus `modules.dep`). LineageOS Recovery has no `zstd`
binary, so convert it to gzip on the host first:

```sh
zstd -dc artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst \
  | gzip -1 > /tmp/r8q-modules.tar.gz
adb push /tmp/r8q-modules.tar.gz /tmp/r8q-modules.tar.gz
adb shell 'mkdir -p /mnt/rootfs/lib/modules && tar -xzf /tmp/r8q-modules.tar.gz -C /mnt/rootfs/lib/modules && rm -f /tmp/r8q-modules.tar.gz'
adb shell 'ls -d /mnt/rootfs/lib/modules/7.3.0-rc6-omamobile-push1 && ls -l /mnt/rootfs/lib/modules/7.3.0-rc6-omamobile-push1/modules.dep'
```

`/lib` is a symlink to `usr/lib` in Arch Linux ARM, so the files land in
`/usr/lib/modules/7.3.0-rc6-omamobile-push1`. The boot image and modules are a
matched pair: without these modules the display stays on simpledrm/black screen
and msm/GPU/audio/Wi-Fi will not work.

### 6.5 Add proprietary firmware from your own device

Copy the `.mbn` files extracted from your stock firmware into `fw/` on the host
together with the `.jsn` files copied from the overlay (see `firmware/README.md`
for hashes and the full list), verify the whole directory, then:

```sh
scripts/verify-firmware.sh fw
adb shell 'mkdir -p /mnt/rootfs/lib/firmware/qcom/sm8250/samsung/r8q'
adb push fw/a650_zap.mbn fw/adsp.mbn fw/cdsp.mbn fw/slpi.mbn fw/venus.mbn \
  /mnt/rootfs/lib/firmware/qcom/sm8250/samsung/r8q/
adb shell 'ls -l /mnt/rootfs/lib/firmware/qcom/sm8250/samsung/r8q/'
```

The `.jsn` files are already in the overlay; the proprietary `.mbn` files are
never stored in git. If your `fw/` also has `.jsn` from your own stock dump,
pushing them as well is optional (the overlay copies already match the reference
hashes). If `verify-firmware.sh fw` fails, re-check which directory you pass;
the script expects all 11 files directly inside its argument directory.

### 6.6 Bootstrap user, SSH access and systemd units

Generate an SSH key on the host if you do not have one:

```sh
ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519
```

Push the helper script and your public key, then run the bootstrap on the
mounted rootfs:

```sh
adb push scripts/bootstrap-rootfs.sh /tmp/bootstrap-rootfs.sh
adb push ~/.ssh/id_ed25519.pub /tmp/r8q-root.pub
adb shell 'ROOT=/mnt/rootfs sh /tmp/bootstrap-rootfs.sh --pubkey /tmp/r8q-root.pub --swap-gib 4'
```

Expected last line: `rootfs bootstrap OK: root=/mnt/rootfs user=coshick
uid=1000 swap=4G`. The script:

- renames the default ALARM user `alarm` to `coshick` (uid/gid 1000), moves
  `/home/alarm` to `/home/coshick` and creates the `/home/alarm -> coshick`
  compatibility symlink;
- installs your public key for `root` and `coshick`, so key-based root SSH works
  on first boot with Arch's default `PermitRootLogin prohibit-password`;
- writes hostname `s20fe`, `/etc/fstab`, and enables the r8q systemd units
  (USB NCM gadget, GPU/GPU boost, battery, wedge guard, Bluetooth agent,
  Moscow time sync, getty autologin, NetworkManager/Bluetooth when installed);
- creates a 4 GiB `/swapfile` (use `--swap-gib 0` to skip);
- fixes ownership: system paths `root:root`, `/home/coshick` `1000:1000`.

Optionally set a root password hash before first boot (otherwise set passwords
after logging in via SSH in §9): generate a hash on the host with
`openssl passwd -6` and pass it with `--root-hash '<hash>'`.

Verify and unmount cleanly:

```sh
adb shell 'ls -l /mnt/rootfs/root/.ssh/authorized_keys /mnt/rootfs/home/coshick/.ssh/authorized_keys'
adb shell 'sync; umount /mnt/rootfs; sync'
adb shell 'grep /mnt/rootfs /proc/mounts || echo UNMOUNTED'
```

## 7. Flash the Arch boot image to `recovery` (`/dev/sda24`) and set the BCB

Still in LineageOS Recovery root ADB, with `/mnt/rootfs` unmounted:

```sh
adb push artifacts/recovery-omamobile-binfmt-20261217.img /tmp/rec.img
adb shell 'dd if=/tmp/rec.img of=/dev/block/by-name/recovery bs=4M conv=fsync && sync'
adb shell 'sha256sum /tmp/rec.img /dev/block/by-name/recovery'
```

Both SHA-256 values must be
`5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422`. The image
is 82,694,144 bytes and targets only `recovery`. Never write it to
`/dev/block/by-name/boot`.

Now write the Android BCB command `boot-recovery` into the first 32 bytes of
`misc` so stock ABL keeps selecting `recovery` (`sda24`) on every boot:

```sh
adb shell 'head -c 32 /dev/zero > /tmp/bcb.bin && \
  printf "boot-recovery" | dd of=/tmp/bcb.bin bs=1 conv=notrunc 2>/dev/null && \
  dd if=/tmp/bcb.bin of=/dev/block/by-name/misc bs=32 count=1 conv=notrunc && sync'
adb shell 'xxd -l 32 /dev/block/by-name/misc'
```

The first bytes must read `626f 6f74 2d72 6563 6f76 6572 7900 0000`
(`boot-recovery` + zero padding). This matches the reference phone
(`/proc/cmdline` contains `androidboot.boot_recovery=1`). Clean up temporary
files and reboot out of LineageOS Recovery:

```sh
adb shell 'rm -f /tmp/rec.img /tmp/bcb.bin /tmp/bootstrap-rootfs.sh /tmp/r8q-root.pub'
adb shell 'sync; reboot'
```

The phone now boots stock ABL -> `sda24` (our Arch boot image) -> auto-repair
ramdisk -> `/dev/sda36` -> systemd.

## 8. First boot and first SSH login

The first boot takes roughly 10-60 seconds. The display may stay black or show
a tty console until systemd loads the GPU/display modules; that is expected.
The phone exposes a USB NCM gadget (`1d6b:0104`, IP `172.16.42.1/24`).

On the host, find the new USB network interface and configure its address:

```sh
ip -br link
# Example: enp9s0f3u3 is the phone's USB NCM interface
IFACE=enp9s0f3u3
sudo ip addr replace 172.16.42.2/24 dev "$IFACE"
sudo ip link set "$IFACE" up
ip -br addr show "$IFACE"
```

Now SSH in with your key:

```sh
ssh -i ~/.ssh/id_ed25519 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  root@172.16.42.1
```

First checks on the phone:

```sh
uname -r                         # 7.3.0-rc6-omamobile-push1
cat /proc/cmdline                # includes androidboot.boot_recovery=1
cat /proc/sys/fs/binfmt_misc/status   # enabled
uptime -s
ip -br addr
```

If `lsusb` shows the NCM gadget (`1d6b:0104`) but SSH does not answer, wait a
little longer (first boot can still be starting systemd). If there is no SSH
and no network at all, the initramfs failure path exposes a telnet root shell on
`172.16.42.1:23` — see §11.3.

## 9. Finish the Arch installation over SSH

### 9.1 Give the phone internet through the USB link

The phone routes `default via 172.16.42.2` and uses `1.1.1.1` as DNS. Enable
NAT on the host (replace `$UPLINK` with your internet interface from
`ip route show default`):

```sh
UPLINK=eno1    # or wlan0, etc.
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -o "$UPLINK" -j MASQUERADE
sudo iptables -A FORWARD -i "$IFACE" -o "$UPLINK" -j ACCEPT
sudo iptables -A FORWARD -i "$UPLINK" -o "$IFACE" -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
```

If your host uses firewalld/ufw/nftables, add an equivalent masquerade/forward
rule for the USB interface. Test from the phone:

```sh
ping -c 2 1.1.1.1
curl -sI https://archlinuxarm.org | head -n 1
```

### 9.2 Clock, keyring, package upgrade and base packages

RTC starts unset after a clean format. Set the clock before pacman keyring
operations:

```sh
date -u
timedatectl set-ntp true
timedatectl status
```

If NTP is blocked, run `date -u +%s` on the host and on the phone run
`date -u -s @<epoch-from-host>`. Then:

```sh
pacman-key --init
pacman-key --populate archlinuxarm
pacman -Syu --noconfirm
```

Push the package list from the host repository and install it on the phone:

```sh
# on the host, from the repository root:
scp -i ~/.ssh/id_ed25519 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  rootfs/packages-explicit.txt root@172.16.42.1:/root/packages-explicit.txt
```

```sh
# on the phone:
pacman -S --needed --noconfirm - < /root/packages-explicit.txt
```

If the `[aur]` section in `/etc/pacman.conf` fails (ALARM has no AUR repo), edit
`/etc/pacman.conf` and comment out the `[aur]` section and its `Include` line.
If a mirror is stale, replace `/etc/pacman.d/mirrorlist` with
`Server = http://mirror.archlinuxarm.org/$arch/$repo` (or a current mirror).

### 9.3 Users, locale, modules and reboot

```sh
locale-gen
passwd root
passwd coshick
for g in wheel audio input render video seat; do
  getent group "$g" >/dev/null || groupadd -r "$g"
done
usermod -aG wheel,audio,input,render,video,seat coshick
depmod -a 7.3.0-rc6-omamobile-push1
ls /lib/modules/7.3.0-rc6-omamobile-push1/msm.ko
ls /lib/firmware/qcom/sm8250/samsung/r8q/
sync
systemctl reboot
```

After the reboot, SSH should come back over the same `172.16.42.1` address.
Log in as `coshick` (key is already in `/home/coshick/.ssh/authorized_keys`) or
`root` and continue with §10.

## 10. Verification checklist

Run on the phone after the final reboot:

```sh
uname -r                                      # 7.3.0-rc6-omamobile-push1
zcat /proc/config.gz | grep CONFIG_BINFMT_MISC=y
cat /proc/sys/fs/binfmt_misc/status           # enabled
cat /proc/cmdline                             # has androidboot.boot_recovery=1
sha256sum /dev/disk/by-partlabel/recovery     # 5b2ad5b9...4622
systemctl --failed
systemctl is-active NetworkManager bluetooth r8q-usb-gadget r8q-gpu 2>/dev/null
lsmod | grep -E 'msm|qcom_iris|max77705_usbc|ath11k|btqca|hci'
tune2fs -l /dev/disk/by-partlabel/userdata | grep -E 'Filesystem volume name|Filesystem features|Filesystem state'
dmesg | grep -Ei 'EXT4-fs error|gpu fault|smmu' | tail -n 20
```

Expected: `Filesystem volume name: arch-r8q`, `has_journal` in features, clean
state, zero `EXT4-fs error`, no GPU/SMMU faults, `systemctl --failed` empty (or
only services whose packages you did not install). Hardware status details and
desktop checks are in [`README.md`](README.md) §5; Russian summary in
[`README.ru.md`](README.ru.md).

## 11. Updates, recovery and rollback

### 11.1 Updating the boot image and modules from running Arch

Never mix a boot image with modules from a different kernel release. Install
the matching module bundle first, run `depmod`, then flash `sda24`:

```sh
# on the host, if the new files are not on the phone yet:
scp artifacts/modules-<release>.tar.zst root@172.16.42.1:/root/
scp artifacts/recovery-<...>.img root@172.16.42.1:/root/
scp scripts/flash-recovery.sh root@172.16.42.1:/root/

# on the phone:
tar --zstd -xpf /root/modules-<release>.tar.zst -C /lib/modules/
depmod -a <release>
ls /lib/modules/<release>/modules.dep
bash /root/flash-recovery.sh /root/recovery-<...>.img /dev/sda24 --yes
systemctl reboot
```

`scripts/flash-recovery.sh` refuses images with wrong header/size, backs up the
current `/dev/sda24` to `/root/sda24-backup-<timestamp>.img`, writes with
`conv=fsync`, and verifies the read-back SHA-256. Keep a known-good image and
matching modules on the PC and on the phone.

From Download Mode (when Arch is not running), flash only `recovery` with
`samloader flash --wait -p RECOVERY <image>`; make sure the matching modules
are already on `userdata` before booting.

### 11.2 ext4 auto-repair and the failure path

The current boot image (`recovery-omamobile-binfmt-20261217.img`) contains the
auto-repair ramdisk. On every boot it checks the ext4 superblock state and
recover flag; if the filesystem is dirty it runs `e2fsck -p` and falls back to
`e2fsck -f -y`, logs to `/tmp/auto-fsck.log` (and best-effort to `/logs/auto-fsck.txt`
on a FAT ESP if one is present), then mounts `/dev/sda36` and `switch_root`s to
systemd. Do not hard-reset the phone during writes or fsck.

If `e2fsck` fails, `userdata` cannot be mounted, or systemd is missing, the
initramfs stops in failure mode: it keeps printing a heartbeat on the console
and brings up an NCM gadget plus a **root telnet shell on `172.16.42.1:23`**
(no password; USB-only). See §11.3 for access and recovery. The tracked rescue
ramdisk (`boot/ramdisk-rescue.cpio.gz`, `boot/rescue_init`) and its build notes
are described in [`boot/README.md`](boot/README.md) for severe persistent
corruption.

### 11.3 Failure-mode telnet shell (emergency access)

When the initramfs cannot mount/boot the rootfs it creates the same NCM gadget
with IP `172.16.42.1/24` and starts `telnetd` on port 23. On the host:

```sh
IFACE=enp9s0f3u3
sudo ip addr replace 172.16.42.2/24 dev "$IFACE"
sudo ip link set "$IFACE" up
telnet 172.16.42.1 23
# or: nc 172.16.42.1 23
```

Useful commands in that BusyBox root shell:

```sh
cat /proc/uptime
cat /tmp/auto-fsck.log
umount /newroot 2>/dev/null
/usr/bin/e2fsck -f -y /dev/sda36
mount -t ext4 /dev/sda36 /newroot
ls /newroot/usr/lib/systemd/systemd
sync; reboot
```

If `/dev/sda36` cannot be repaired or SSH/key access is lost, you can also
return to **LineageOS Recovery without touching userdata**:

1. Enter Download Mode (`Vol-Down + Power` 7-10 s, then `Vol-Up + Vol-Down`
   while plugging USB; `lsusb` must show `04e8:685d`).
2. Flash Lineage recovery + vbmeta again:
   `samloader flash --wait -p RECOVERY lineage_r8q/recovery.img -p VBMETA lineage_r8q/vbmeta.img`.
3. Boot LineageOS Recovery and `Advanced` -> `Enable ADB`.
4. Repair or edit `userdata` while unmounted:
   `adb shell 'umount /data /mnt/rootfs 2>/dev/null; e2fsck -f -y /dev/block/by-name/userdata'`
   (or remount at `/mnt/rootfs` and fix files, keys or modules manually).
5. If only the boot image was bad, push a known-good image and write it back to
   `recovery` (`dd if=/tmp/rec.img of=/dev/block/by-name/recovery bs=4M conv=fsync`),
   verify the SHA-256, make sure `misc` still has `boot-recovery`, and reboot.

### 11.4 Critical Download Mode / wrong kernel -> full stock restore

If a wrong/incompatible kernel, boot image or `vbmeta` was flashed (or the
82,694,144-byte image was written to the wrong partition), the phone can stop in
**Download Mode** with red error text (`SECURE CHECK FAIL`, `KERNEL`, `recovery`,
etc.) or reboot into Download Mode instead of Linux. This is not a brick:
Download Mode is the bootloader's flashing mode and remains usable while the
bootloader is intact and unlocked. Do not panic, do not flash random images,
and never write the 82 MB image to `boot` (`sda23`).

**Step 1 — get a clean Download Mode and verify USB.**

- Unplug USB. Hold **Vol-Down + Power** for 7-10 seconds until the screen goes
  black. Immediately hold **Vol-Up + Vol-Down**, plug the USB cable, and press
  **Vol-Up** at the warning screen.
- `lsusb | grep 04e8:685d` must show `04e8:685d`. If missing, repeat with another
  USB data cable/port (no hub), and let the phone charge for a minute.
- If `samloader` times out with a handshake error, unplug/replug and repeat.
  `samloader detect` or `odin4 -l` should list the device; as a fallback USB
  backend try `samloader flash --wait --usb-backend vcom ...`.

**Step 2 — choose: quick Arch restore (no wipe) or full stock restore.**

- **Quick Arch restore** (only the boot image is bad and `userdata` is intact):
  from Download Mode flash only a known-good image to `RECOVERY`:

  ```sh
  samloader flash --wait -p RECOVERY artifacts/recovery-omamobile-stable-all-final.img
  # or: artifacts/recovery-omamobile-binfmt-20261217.img
  ```

  This does not erase `userdata`; verify the SHA-256 after boot. Keep the
  original `misc` BCB (`boot-recovery`) so ABL keeps booting `sda24`.
- **Full stock restore** (recommended for a clean stock Android, or if the boot
  chain/`vbmeta` is broken): use a complete **SM-G780G (r8q)** stock firmware
  package. Reference tested firmware: `G780GXXU3CVC2` / `G780GOXM3CVC1`
  (Android 12, bootloader U3) with `BL`, `AP`, `CP` and `CSC` (or `HOME_CSC`)
  `.tar.md5` files. Never flash firmware for another model; a newer bootloader
  revision cannot be downgraded.

  The tested firmware was downloaded from Samsung FUS with `samloader 2.2.0`
  and is not mirrored in this repository or Releases. Source/version:
  `G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2`, region `SER`
  (Russia), `G780GXXU3CVC2_SER.zip` (6,901,412,814 bytes); browser mirrors:
  [SamMobile SM-G780G / SER](https://www.sammobile.com/samsung/galaxy-s20-fe/firmware/SM-G780G/SER/)
  and [SamFrew SM-G780G](https://samfrew.com/model/SM-G780G/).

  ```sh
  samloader check-update --model SM-G780G --region SER --all
  samloader download \
    --model SM-G780G --region SER \
    --version "G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2" \
    -o G780GXXU3CVC2_SER.zip
  mkdir -p stock_CVC2 && unzip -o G780GXXU3CVC2_SER.zip -d stock_CVC2
  cd stock_CVC2
  ```

**Step 3 — clear the persistent `misc` BCB.**

After the Arch/Lineage setup, `misc` contains the BCB `boot-recovery`, which
makes stock ABL boot the `recovery` partition every time. If you flash stock
while it is set, stock Android may keep booting stock recovery instead of the
system. Clear it first from LineageOS Recovery root ADB (you can flash Lineage
recovery + vbmeta from Download Mode as in §4, boot `Vol-Up + Power`, and enable
`Advanced -> Enable ADB`):

```sh
adb shell 'dd if=/dev/zero of=/dev/block/by-name/misc bs=32 count=1 conv=notrunc && sync'
```

Then reboot to Download Mode (`adb reboot download` or the key combo above).

**Step 4 — verify and flash the full stock package.**

Check the MD5 sums first. Run from `stock_CVC2/` with the extracted firmware
files; the reference names are:

```text
BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5
AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5
CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5
CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
HOME_CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

Verify MD5 and flash all four parts with `samloader 2.2.0` (exact SM-G780G /
SER command; `CSC_*` = full wipe, `HOME_CSC_*` = keep data):

```sh
samloader verify-md5 \
  BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5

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
odin4 \
  -b BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -a AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  -c CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -s CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -d "$DEV"
```

Use `CSC_...` for a full wipe (clean stock) or `HOME_CSC_...` only if you
intentionally want to keep `userdata`. Odin3/Odin4 GUI or Heimdall can be used
with the same four slots BL/AP/CP/CSC. Do not unplug the USB cable while
flashing and do not flash only `AP` — all four parts are required. If your
firmware filenames differ slightly, pass the exact paths instead of the globs.

**Step 5 — first stock boot.**

The phone reboots automatically; the first Android boot takes 5-10 minutes. If
it stays on the Samsung logo or in stock recovery, boot stock recovery and run
**Factory data reset**, then reboot. If FRP asks for the previously synced
Google account, use that account. The bootloader remains unlocked (orange
warning); do not relock it unless the phone is 100% stock and you accept another
full wipe. To return to Arch later, repeat this guide from §3.

### 11.5 Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `adb devices` is empty in recovery | ADB not enabled or stale server | `Advanced -> Enable ADB`; `adb kill-server && adb devices` |
| Download Mode not detected | Wrong key timing/port/cable | Re-enter Download Mode cleanly; check `lsusb` for `04e8:685d`; try another port/cable without hub |
| `samloader` handshake timeout | Stale USB session / concurrent flasher | Unplug, re-enter Download Mode, run one flasher only (`samloader flash --wait ...`) |
| ABL drops to Download Mode with red text | Wrong partition (`boot`), corrupt image, locked bootloader, or wrong vbmeta | Verify SHA-256/size `82694144`; flash only to `RECOVERY`/`sda24`; flash Lineage `vbmeta.img`; confirm bootloader unlocked |
| Black screen, no SSH, no gadget | Missing modules or firmware, or rootfs not extracted properly | Boot Lineage recovery/failure shell; verify `/mnt/rootfs/lib/modules/7.3.0-rc6-omamobile-push1/msm.ko` and firmware `.mbn`; redo §6.3-6.5; `depmod -a 7.3.0-rc6-omamobile-push1` |
| `Permission denied (publickey)` over SSH | Key not installed or wrong user/key | Re-run §6.6 with your `~/.ssh/id_ed25519.pub`; check `/root/.ssh/authorized_keys`; use `-i ~/.ssh/id_ed25519` |
| Phone has no internet over USB | Host IP/NAT missing | Configure host `172.16.42.2/24` on USB interface and NAT rules (§9.1) |
| `pacman` signature/clock errors | Clock at 1970 / stale keyring | `timedatectl set-ntp true` or set `date -u -s @<host-epoch>`; `pacman-key --init && pacman-key --populate archlinuxarm` |
| `pacman` 404 or `[aur]` errors | Stale mirror or ALARM has no AUR repo | Update `/etc/pacman.d/mirrorlist`; comment out `[aur]` in `/etc/pacman.conf` |
| `EXT4-fs error` after power loss | Dirty filesystem | Normal boot auto-runs `e2fsck`; if it fails, use §11.3 telnet shell; avoid hard resets while mounted |
| Display only simpledrm / no GPU | Modules missing or firmware absent | Install matching module bundle, `.mbn` files, `depmod`; verify with §10 |

## 12. Security and cleanup

- After first login set strong passwords for `root` and `coshick`; the key in
  `authorized_keys` is your primary access.
- The failure-mode telnet shell on `172.16.42.1:23` is unauthenticated by design
  (USB gadget only). Do not leave the phone connected to untrusted USB ports
  while in failure mode; remove temporary files after setup.
- Never commit private RSA/AVB keys, stock firmware, `.mbn` files, partition
  backups, personal configs, Wi-Fi credentials or VPN configs. The repository's
  `rootfs/` is sanitized; keep it that way.
- The tested reference build and all checksums are documented in
  [`README.md`](README.md), [`reference/README.md`](reference/README.md) and
  [`boot/README.md`](boot/README.md).
- This is an unofficial community project, not affiliated with Samsung,
  Qualcomm, Google or Arch Linux; see the full disclaimer in
  [`README.md`](README.md) §12. Flashing is at your own risk.
