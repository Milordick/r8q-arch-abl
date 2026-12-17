# Arch Linux ARM rootfs overlay

`rootfs/` contains the r8q-specific files copied over a fresh Arch Linux ARM
`aarch64` root filesystem. The user is `coshick` (uid/gid 1000, groups `wheel`,
`audio`, `input`, `render`, `video`, `seat`); `/home/alarm` is a compatibility
symlink to `/home/coshick`.

Contents:

- `etc/systemd/system/`: r8q core units (usbc, gpu, gpu-boost 587 MHz, battery,
  usb-gadget, wedge-guard, clock restore/save, bluetooth config/agent,
  low-battery guard, UVLO watch, Moscow time sync), getty autologin on tty1.
  Enabled in the reference build: `r8q-usbc`, `r8q-gpu`, `r8q-gpu-boost`,
  `r8q-battery`, `r8q-usb-gadget`, `r8q-wedge-guard`, `r8q-clock-restore`,
  `r8q-bt-config`, `r8q-bt-agent`, `NetworkManager`, `bluetooth`,
  `moscow-time-sync.timer`, `r8q-clock-save.timer`, `getty@tty1`.
  `r8q-cpuidle`, `r8q-lowbat-guard`, `r8q-uvlo-watch` are installed but disabled
  in the reference image.
- `etc/udev/rules.d/80-r8q-gpu.rules`: GPU/GMU are intentionally not pinned to
  `power/control=on`; a runtime-PM pin prevents `a6xx_recover` from collapsing
  the CX GDSC after a GPU fault. GENI/I2C/UART runtime PM stays on.
- `etc/udev/rules.d/80-r8q-stability.rules`, `90-r8q-backlight.rules`,
  `99-qcom-iris-dmaheap.rules`, `etc/modprobe.d/r8q-*.conf`,
  `etc/modprobe.d/99-qcom-iris.conf` (`qcom_iris cached_capture=1`),
  `etc/sysctl.d/90-r8q-*.conf`.
- `usr/lib/dri/vpu_drv_video.so`: GPLv2 aarch64 VA-API decode driver built from
  `third_party/iris-vaapi/iris-vaapi-src-dumbfix-20261217.tar.gz` (see
  `third_party/README.md`); enables H.264/HEVC/VP9 VA-API on `qcom-iris` with
  the 896x480 sizeimage-padding fix.
- `etc/systemd/network/10-usb0.network`: USB NCM gadget `172.16.42.1/24`
  (SSH over USB).
- `etc/NetworkManager/conf.d/10-r8q-unmanaged.conf`: only `usb0` is unmanaged;
  `en*`/`eth*` are managed. `Dock Ethernet.nmconnection`: DHCP, metric 100,
  preferred over Wi-Fi. `Redmi USB.nmconnection`: static `172.16.42.2/24`,
  `never-default=yes`, IPv6 disabled. `wifi-home.nmconnection.example` is a
  sanitized template; real SSID/PSK are not stored in the repository.
- `etc/sysctl.d/90-r8q-arp-flux.conf`: `arp_ignore=1`, `arp_announce=2` for the
  dual-interface LAN setup (Ethernet + Wi-Fi on the same subnet).
- `etc/bluetooth/main.conf`: `AlwaysPairable`, `FastConnectable`,
  `JustWorksRepairing=always`, `Experimental`, `ReconnectAttempts=7`,
  `AutoEnable=true`.
- `usr/local/bin/`: r8q scripts (display/DP auto-switch, bypass control, clock
  save/restore, cpufreq/cpuidle, DP orientation flip, GPU 587 MHz pin, Hyprland
  session bootstrap, Bluetooth config/agent, low-battery guards, wedge guard,
  NTP Moscow time sync).
- `home/coshick/`: shell profiles, Hyprland configs under `.config/hypr`
  (DP 144 Hz/DSI 120 Hz rules, Alt+Shift layout, PC pointer speed, `hypridle`
  with no automatic idle actions), sanitized Quickshell `ii` config and
  `illogical-impulse/config.json`, GTK/font/fuzzel/foot/kitty configs.
- `usr/share/alsa/ucm2/`: UCM2 configs for the `SamsungGalaxyS2` sound card
  (`sm8250`), speaker/earpiece/headset/mic routing.
- `usr/lib/firmware/qcom/sm8250/samsung/r8q/*.jsn`: service registry JSONs only;
  proprietary `.mbn` files are not included (see `firmware/README.md`).
- `packages-explicit.txt`: 164 explicit pacman packages from the reference
  Arch install (including Hyprland/Quickshell/KDE/WirePlumber/NetworkManager/
  PipeWire/Mesa 26.3.2-era packages and build dependencies). Install with
  `pacman -S --needed - < rootfs/packages-explicit.txt` inside the target
  rootfs; review package availability if installing from a later mirror.

The full end-4/dots-hyprland-ii and Bibata cursor tarballs used during bring-up
are in `desktop/` (`dots-hyprland-ii.tgz`, `bibata-cursor.tgz`). They are
third-party assets; the files in `rootfs/home/coshick/.config/` already contain
the reference customizations.

Reference rootfs notes: `/dev/sda36` is formatted ext4 with label `arch-r8q`,
hostname `s20fe`, timezone `Europe/Moscow`, locale `ru_RU.UTF-8` enabled in
`/etc/locale.gen`, root and user login are configured during installation. The
reference phone's ext4 was repaired offline and now has `has_journal` (journal
inode 8), state clean, zero `EXT4-fs error`, and an auto-repair initramfs that
runs `e2fsck` when the superblock is dirty; `/root/rescue-fsck.log` records the
repair (`rc=0`). The current kernel has `CONFIG_BINFMT_MISC=y` built in and
systemd mounts `/proc/sys/fs/binfmt_misc` automatically (`status=enabled`). Do
not ship user keys, VPN configs, browser profiles, machine-id or saved Wi-Fi
credentials in a public repository.
