#!/bin/sh
# Configure an extracted Arch Linux ARM rootfs for r8q first boot.
# Runs as root in LineageOS Recovery ADB shell, or on a mounted host rootfs.
#
# Usage:
#   ROOT=/mnt/rootfs sh scripts/bootstrap-rootfs.sh \
#       [--pubkey FILE] [--root-hash HASH] [--swap-gib N]
#
# Applies: alarm -> coshick rename, /home/alarm symlink, systemd unit links,
# root/user SSH authorized_keys, /etc/fstab, hostname, optional root password
# hash and swapfile, and ownership cleanup. Extract Arch base + repo rootfs
# overlay + modules/firmware first, then run this script.
set -eu

ROOT="${ROOT:-/mnt/rootfs}"
PUBKEY=""
ROOT_HASH=""
SWAP_GIB="${SWAP_GIB:-0}"

while [ $# -gt 0 ]; do
    case "$1" in
        --pubkey) PUBKEY="${2:?}"; shift 2 ;;
        --root-hash) ROOT_HASH="${2:?}"; shift 2 ;;
        --swap-gib) SWAP_GIB="${2:?}"; shift 2 ;;
        -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
        *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
done

ROOT="${ROOT%/}"
[ -f "$ROOT/etc/passwd" ] || { echo "not an extracted rootfs: $ROOT/etc/passwd missing" >&2; exit 1; }

# Rename the default ALARM user alarm -> coshick (uid/gid 1000).
if grep -q '^alarm:' "$ROOT/etc/passwd"; then
    sed -i 's/^alarm:/coshick:/; s#/home/alarm:#/home/coshick:#' "$ROOT/etc/passwd"
fi
for f in etc/shadow etc/group etc/gshadow; do
    if [ -f "$ROOT/$f" ] && grep -q '^alarm:' "$ROOT/$f"; then
        sed -i 's/^alarm:/coshick:/' "$ROOT/$f"
    fi
done
grep -q '^coshick:' "$ROOT/etc/passwd" || \
    printf 'coshick:x:1000:1000::/home/coshick:/bin/bash\n' >> "$ROOT/etc/passwd"
grep -q '^coshick:' "$ROOT/etc/group" || \
    printf 'coshick:x:1000:\n' >> "$ROOT/etc/group"

# Move /home/alarm to /home/coshick unless overlay already created it.
if [ -d "$ROOT/home/alarm" ] && [ ! -L "$ROOT/home/alarm" ]; then
    if [ ! -d "$ROOT/home/coshick" ]; then
        mv "$ROOT/home/alarm" "$ROOT/home/coshick"
    else
        rm -rf "$ROOT/home/alarm"
    fi
fi
mkdir -p "$ROOT/home/coshick"
ln -sfn coshick "$ROOT/home/alarm"

# Optional root password hash (generate on host: openssl passwd -6).
if [ -n "$ROOT_HASH" ]; then
    case "$ROOT_HASH" in
        \$*) ;;
        *) echo "root hash must start with '\$'" >&2; exit 1 ;;
    esac
    sed -i "s|^root:[^:]*:|root:${ROOT_HASH}:|" "$ROOT/etc/shadow"
fi

# SSH public key for root and coshick (key login works with default
# PermitRootLogin prohibit-password before any account setup).
if [ -n "$PUBKEY" ]; then
    [ -s "$PUBKEY" ] || { echo "empty public key: $PUBKEY" >&2; exit 1; }
    mkdir -p "$ROOT/root/.ssh" "$ROOT/home/coshick/.ssh"
    cat "$PUBKEY" > "$ROOT/root/.ssh/authorized_keys"
    cat "$PUBKEY" > "$ROOT/home/coshick/.ssh/authorized_keys"
    chmod 700 "$ROOT/root/.ssh" "$ROOT/home/coshick/.ssh"
    chmod 600 "$ROOT/root/.ssh/authorized_keys" "$ROOT/home/coshick/.ssh/authorized_keys"
fi

# Hostname and fstab (root is mounted by the initramfs via GPT PARTNAME).
printf 's20fe\n' > "$ROOT/etc/hostname"
printf '# root is mounted by the r8q initramfs via GPT PARTNAME=userdata\n/swapfile none swap defaults,pri=10 0 0\n' > "$ROOT/etc/fstab"

# Enable the reference systemd units (same list as scripts/install-rootfs.sh).
enable_unit() {
    mkdir -p "$ROOT/etc/systemd/system/$1"
    ln -sfn "$3" "$ROOT/etc/systemd/system/$1/$2"
}
enable_unit multi-user.target.wants r8q-usbc.service /etc/systemd/system/r8q-usbc.service
enable_unit multi-user.target.wants r8q-gpu.service /etc/systemd/system/r8q-gpu.service
enable_unit multi-user.target.wants r8q-gpu-boost.service /etc/systemd/system/r8q-gpu-boost.service
enable_unit multi-user.target.wants r8q-battery.service /etc/systemd/system/r8q-battery.service
enable_unit multi-user.target.wants r8q-usb-gadget.service /etc/systemd/system/r8q-usb-gadget.service
enable_unit multi-user.target.wants r8q-wedge-guard.service /etc/systemd/system/r8q-wedge-guard.service
enable_unit multi-user.target.wants r8q-bt-config.service /etc/systemd/system/r8q-bt-config.service
enable_unit multi-user.target.wants NetworkManager.service /usr/lib/systemd/system/NetworkManager.service
enable_unit multi-user.target.wants bluetooth.service /usr/lib/systemd/system/bluetooth.service
enable_unit sysinit.target.wants r8q-clock-restore.service /etc/systemd/system/r8q-clock-restore.service
enable_unit bluetooth.target.wants r8q-bt-config.service /etc/systemd/system/r8q-bt-config.service
enable_unit bluetooth.target.wants r8q-bt-agent.service /etc/systemd/system/r8q-bt-agent.service
enable_unit timers.target.wants moscow-time-sync.timer /etc/systemd/system/moscow-time-sync.timer
enable_unit timers.target.wants r8q-clock-save.timer /etc/systemd/system/r8q-clock-save.timer
enable_unit getty.target.wants getty@tty1.service /usr/lib/systemd/system/getty@.service

# Optional swapfile (4 GiB recommended).
if [ "$SWAP_GIB" != "0" ] && [ ! -e "$ROOT/swapfile" ]; then
    fallocate -l "${SWAP_GIB}G" "$ROOT/swapfile" 2>/dev/null || \
        dd if=/dev/zero of="$ROOT/swapfile" bs=1M count=$((SWAP_GIB * 1024)) 2>/dev/null
    chmod 600 "$ROOT/swapfile"
fi

# Ensure r8q helper scripts stay executable.
[ -d "$ROOT/usr/local/bin" ] && chmod 755 "$ROOT"/usr/local/bin/* 2>/dev/null || true

# Ownership: system paths root:root, user home coshick (uid/gid 1000).
if [ "$(id -u)" = "0" ]; then
    chown 0:0 "$ROOT" 2>/dev/null || true
    for d in etc usr lib root opt var boot srv; do
        if [ -e "$ROOT/$d" ]; then chown -R 0:0 "$ROOT/$d"; fi
    done
    for f in "$ROOT"/*; do
        case "${f##*/}" in home|proc|sys|dev|tmp|run|mnt) ;; *) chown 0:0 "$f" 2>/dev/null || true ;; esac
    done
    if [ -d "$ROOT/home/coshick" ]; then chown -R 1000:1000 "$ROOT/home/coshick"; fi
    if [ -d "$ROOT/root/.ssh" ]; then chown -R 0:0 "$ROOT/root/.ssh"; fi
fi

sync
echo "rootfs bootstrap OK: root=$ROOT user=coshick uid=1000 swap=${SWAP_GIB}G"
