#!/usr/bin/env python3
"""Sync system clock over NTP (UDP/123), retrying until network is ready."""
import ctypes
import socket
import struct
import sys
import time

SERVERS = [
    "time.google.com",
    "time.cloudflare.com",
    "pool.ntp.org",
    "0.arch.pool.ntp.org",
]

NTP_EPOCH_OFFSET = 2208988800


class Timespec(ctypes.Structure):
    _fields_ = [("tv_sec", ctypes.c_long), ("tv_nsec", ctypes.c_long)]


def query_ntp(host, timeout=1.5):
    infos = socket.getaddrinfo(host, 123, socket.AF_INET, socket.SOCK_DGRAM)
    for family, socktype, proto, _, sockaddr in infos:
        s = socket.socket(family, socktype, proto)
        s.settimeout(timeout)
        try:
            mono0 = time.monotonic()
            s.sendto(b"\x1b" + 47 * b"\x00", sockaddr)
            data, _ = s.recvfrom(48)
            mono1 = time.monotonic()
            if len(data) < 48:
                continue
            sec, frac = struct.unpack("!II", data[40:48])
            server_ts = (sec - NTP_EPOCH_OFFSET) + frac / 2**32
            if server_ts < 1577836800:  # sanity: before 2020
                continue
            return server_ts + (mono1 - mono0) / 2.0
        except OSError:
            continue
        finally:
            s.close()
    return None


def set_system_time(ts):
    libc = ctypes.CDLL(None, use_errno=True)
    sec = int(ts)
    nsec = int((ts - sec) * 1_000_000_000)
    if nsec < 0:
        sec -= 1
        nsec += 1_000_000_000
    t = Timespec(sec, nsec)
    if libc.clock_settime(0, ctypes.byref(t)) != 0:
        err = ctypes.get_errno()
        raise OSError(err, f"clock_settime failed: errno {err}")


def main():
    deadline = time.monotonic() + 90
    while time.monotonic() < deadline:
        for host in SERVERS:
            ts = query_ntp(host)
            if ts is not None:
                try:
                    set_system_time(ts)
                except OSError as e:
                    print(f"failed to set time: {e}", file=sys.stderr)
                    return 1
                now = time.time()
                print(f"time synced from {host}: {time.strftime('%Y-%m-%d %H:%M:%S %Z', time.localtime(now))}")
                return 0
        time.sleep(2)
    print("failed to sync time from all NTP servers", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
