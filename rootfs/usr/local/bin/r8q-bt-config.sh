#!/bin/sh
set -u
ADDR_FILE=/var/lib/omamobile/bt-public-addr
log() { logger -t r8q-bt-config -- "$*" 2>/dev/null || true; }

i=0
while [ "$i" -lt 40 ]; do
    [ -d /sys/class/bluetooth/hci0 ] && break
    sleep 0.5
    i=$((i + 1))
done
[ -d /sys/class/bluetooth/hci0 ] || exit 0

if ! timeout 3 btmgmt --timeout 2 info </dev/null 2>/dev/null | grep -q '^hci0:'; then
    if timeout 3 btmgmt --timeout 2 --index none config </dev/null 2>/dev/null | grep -q 'missing options:.*public-address'; then
        mkdir -p /var/lib/omamobile
        if [ ! -s "$ADDR_FILE" ]; then
            (umask 077
             od -An -N5 -tx1 /dev/urandom |
                 awk '{ printf "02:%s:%s:%s:%s:%s\n", $1, $2, $3, $4, $5 }' |
                 tr a-f A-F > "$ADDR_FILE")
        fi
        chmod 600 "$ADDR_FILE" 2>/dev/null || true
        timeout 5 btmgmt --timeout 3 --index 0 public-addr "$(cat "$ADDR_FILE")" </dev/null >/dev/null 2>&1 || true
        sleep 1
        log "configured hci0 public-address"
    fi
fi

timeout 5 btmgmt --timeout 3 --index 0 power on </dev/null >/dev/null 2>&1 || true
sleep 1
timeout 5 btmgmt --timeout 3 --index 0 connectable on </dev/null >/dev/null 2>&1 || true
timeout 5 btmgmt --timeout 3 --index 0 bondable on </dev/null >/dev/null 2>&1 || true
log "ensured hci0 powered/connectable/bondable ($(cat "$ADDR_FILE" 2>/dev/null))"
exit 0
