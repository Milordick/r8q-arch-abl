#!/usr/bin/env bash
# Format userdata, extract Arch Linux ARM aarch64 and install the r8q overlay.
# Usage: sudo scripts/install-rootfs.sh /dev/sdX /path/ArchLinuxARM-aarch64-latest.tar.gz --yes
# WARNING: destroys the target partition. Install packages inside the target
# with arch-chroot (see README.md) after this script completes.
set -euo pipefail
if [ "${4:-}" != "--yes" ]; then
    echo "usage: $0 /dev/sdX ArchLinuxARM-aarch64-latest.tar.gz /mnt/r8qroot --yes" >&2
    exit 2
fi
DEV="$1"; TARBALL="$2"; MNT="${3:-/mnt/r8qroot}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -b "$DEV" ] || { echo "not a block device: $DEV" >&2; exit 1; }
[ -f "$TARBALL" ] || { echo "missing tarball: $TARBALL" >&2; exit 1; }
echo "Formatting $DEV as ext4 label arch-r8q (ALL DATA LOST)"
mkfs.ext4 -F -L arch-r8q "$DEV"
mkdir -p "$MNT"
mount "$DEV" "$MNT"
trap 'sync; umount "$MNT" 2>/dev/null || true' EXIT
if command -v bsdtar >/dev/null 2>&1; then
    bsdtar -xpf "$TARBALL" -C "$MNT" --numeric-owner
else
    tar -xpf "$TARBALL" -C "$MNT" --numeric-owner
fi

cp -a "$ROOT/rootfs/." "$MNT/"
python3 - "$MNT" <<'PY'
import pathlib, sys, os, pwd
m = pathlib.Path(sys.argv[1])
# Rename Arch Linux ARM default user alarm -> coshick when present.
passwd = m / 'etc/passwd'
if passwd.exists():
    s = passwd.read_text()
    if 'alarm:' in s:
        s = s.replace('alarm:', 'coshick:').replace('/home/alarm:', '/home/coshick:')
        passwd.write_text(s)
for name in ('shadow', 'group', 'gshadow'):
    p = m / 'etc' / name
    if p.exists() and 'alarm' in p.read_text():
        p.write_text(p.read_text().replace('alarm:', 'coshick:').replace('alarm,', 'coshick,')
                      .replace(',alarm', ',coshick').replace('alarm ', 'coshick '))
if (m / 'home/alarm').exists() and not (m / 'home/coshick').is_symlink():
    if not (m / 'home/coshick').exists():
        (m / 'home/alarm').rename(m / 'home/coshick')
    else:
        os.system(f"cp -a '{m}/home/alarm/.' '{m}/home/coshick/' && rm -rf '{m}/home/alarm'")
(m / 'home/coshick').mkdir(parents=True, exist_ok=True)
# Ensure coshick uid/gid 1000 exists if the tarball had no users.
p = passwd.read_text() if passwd.exists() else 'root:x:0:0:root:/root:/bin/bash\n'
if 'coshick:' not in p:
    p += 'coshick:x:1000:1000::/home/coshick:/bin/bash\n'
    passwd.write_text(p)
    g = m / 'etc/group'
    gs = g.read_text() if g.exists() else 'root:x:0:\n'
    if 'coshick:' not in gs:
        gs += 'coshick:x:1000:\n'
        g.write_text(gs)
# Add coshick to hardware groups present in /etc/group.
g = m / 'etc/group'
if g.exists():
    lines = []
    for line in g.read_text().splitlines():
        parts = line.split(':')
        if len(parts) >= 4 and parts[0] in ('wheel','audio','input','render','video','seat'):
            members = [x for x in parts[3].split(',') if x]
            if 'coshick' not in members:
                members.append('coshick')
            parts[3] = ','.join(members)
        lines.append(':'.join(parts))
    g.write_text('\n'.join(lines) + '\n')
# Root password hash from ROOT_PASSWORD (default root; change after first login).
import subprocess
pw = os.environ.get('ROOT_PASSWORD', 'root')
h = subprocess.check_output(['openssl', 'passwd', '-6', pw], text=True).strip()
sh = m / 'etc/shadow'
if sh.exists():
    lines = []
    for line in sh.read_text().splitlines():
        parts = line.split(':')
        if parts and parts[0] == 'root' and len(parts) > 1:
            parts[1] = h
        lines.append(':'.join(parts))
    sh.write_text('\n'.join(lines) + '\n')
# sshd: allow root password login for USB bring-up (no keyboard on fresh rootfs).
sshd = m / 'etc/ssh/sshd_config'
if sshd.exists():
    lines = [l for l in sshd.read_text().splitlines()
             if not l.strip().startswith(('PermitRootLogin', 'PasswordAuthentication'))]
    lines += ['PermitRootLogin yes', 'PasswordAuthentication yes']
    sshd.write_text('\n'.join(lines) + '\n')
# fstab: swapfile + comment only; initramfs finds userdata by GPT PARTNAME.
(m / 'etc/fstab').write_text(
    '# root is mounted by the switch-root initramfs via GPT PARTNAME=userdata\n'
    '/swapfile none swap defaults,pri=10 0 0\n')
(m / 'etc/hostname').write_text('s20fe\n')
PY

if [ "${SWAP_GIB:-4}" != 0 ]; then
    fallocate -l "${SWAP_GIB:-4}G" "$MNT/swapfile" 2>/dev/null || dd if=/dev/zero of="$MNT/swapfile" bs=1M count=$((${SWAP_GIB:-4}*1024)) status=none
    chmod 600 "$MNT/swapfile"
fi
# Make /home/alarm a compatibility symlink like the reference system.
rm -rf "$MNT/home/alarm"; ln -s coshick "$MNT/home/alarm"
chown -R 1000:1000 "$MNT/home/coshick"
find "$MNT/usr/local/bin" "$MNT/home/coshick/.local/bin" -type f -exec chmod 755 {} + 2>/dev/null || true
# Enable reference systemd units via relative symlinks (no chroot needed).
W="$MNT/etc/systemd/system"
for pair in \
 "multi-user.target.wants/r8q-usbc.service:r8q-usbc.service" \
 "multi-user.target.wants/r8q-gpu.service:r8q-gpu.service" \
 "multi-user.target.wants/r8q-gpu-boost.service:r8q-gpu-boost.service" \
 "multi-user.target.wants/r8q-battery.service:r8q-battery.service" \
 "multi-user.target.wants/r8q-usb-gadget.service:r8q-usb-gadget.service" \
 "multi-user.target.wants/r8q-wedge-guard.service:r8q-wedge-guard.service" \
 "multi-user.target.wants/r8q-bt-config.service:r8q-bt-config.service" \
 "multi-user.target.wants/NetworkManager.service:/usr/lib/systemd/system/NetworkManager.service" \
 "multi-user.target.wants/bluetooth.service:/usr/lib/systemd/system/bluetooth.service" \
 "sysinit.target.wants/r8q-clock-restore.service:r8q-clock-restore.service" \
 "bluetooth.target.wants/r8q-bt-config.service:r8q-bt-config.service" \
 "bluetooth.target.wants/r8q-bt-agent.service:r8q-bt-agent.service" \
 "timers.target.wants/moscow-time-sync.timer:moscow-time-sync.timer" \
 "timers.target.wants/r8q-clock-save.timer:r8q-clock-save.timer" \
 "getty.target.wants/getty@tty1.service:/usr/lib/systemd/system/getty@.service"; do
    link="${pair%%:*}"; target="${pair#*:}"
    mkdir -p "$(dirname "$W/$link")"
    case "$target" in /*) ln -sfn "$target" "$W/$link";; *) ln -sfn "/etc/systemd/system/$target" "$W/$link";; esac
done
sync
echo "Arch rootfs installed on $DEV. Mount/arch-chroot to install packages and run locale-gen."
echo "Root password: ${ROOT_PASSWORD:-root} (change it after first login)."
