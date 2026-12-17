#!/bin/sh
[ -s /var/lib/r8q-clock ] || exit 0
ts=$(cat /var/lib/r8q-clock 2>/dev/null)
case "$ts" in ''|*[!0-9]*) exit 0 ;; esac
[ "$ts" -gt 1700000000 ] || exit 0

# rtc-pm8xxx is loaded as a module and calls rtc_hctosys() on probe, which
# sets the system clock back to the read-only 1970 RTC. Wait until rtc0 has
# registered (and its hctosys update has landed), then restore the saved time.
i=0
while [ ! -e /sys/class/rtc/rtc0 ] && [ "$i" -lt 150 ]; do
    sleep 0.1
    i=$((i + 1))
done
sleep 0.5
date -s "@$ts" >/dev/null 2>&1 || true
# Re-assert once in case the RTC hctosys write raced us at the boundary.
sleep 0.2
cur=$(date +%s 2>/dev/null || echo 0)
case "$cur" in ''|*[!0-9]*) cur=0 ;; esac
[ "$cur" -lt 1700000000 ] && date -s "@$ts" >/dev/null 2>&1 || true
exit 0
