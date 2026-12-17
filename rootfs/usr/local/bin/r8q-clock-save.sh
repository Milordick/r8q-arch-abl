#!/bin/sh
ts=$(date +%s)
[ "$ts" -gt 1700000000 ] || exit 0
printf '%s\n' "$ts" > /var/lib/r8q-clock.tmp && mv /var/lib/r8q-clock.tmp /var/lib/r8q-clock
