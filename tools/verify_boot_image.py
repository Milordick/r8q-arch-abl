#!/usr/bin/env python3
"""Validate an r8q recovery boot image: Android boot v2 header + AVB footer."""
import argparse
import hashlib
import pathlib
import re
import struct
import subprocess
import sys

FMT = "<8s10I16s512s32s1024sIQIIQ"
HDR_LEN = 1660
PAGE_SIZE = 4096
PARTITION_SIZE = 82694144
KEYS = ["magic", "ks", "ka", "rs", "ra", "ss", "sa", "ta", "ps", "hv", "os",
        "name", "cmdline", "id", "extra", "rt", "ro", "hs", "ds", "da"]
REF_SHA = "b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4"
REF_CMDLINE = (
    "console=tty0 console=ttyGS0 consoleblank=0 clk_ignore_unused "
    "pd_ignore_unused panic=10 softlockup_panic=1 rdinit=/init efi=noruntime"
)
REF_KERNEL = "b47d7dd56e76ff80ac4e06742ff0b295b8f2b94e4f02c13075aebe35ac0b4db4"
REF_RAMDISK = "3f00910ba5257623b313db0aa3924e5b2c2044f9cb49922c767cc7f9074e6e4f"
REF_DTB = "be9d4f0b317a46012fa03a24c13e757b42143f3c4094b3c91bdb5960f8f0f552"
SALT = "c87c8f874194bd7fde350e71426ac253760df3146460905df3fc630afc2a0322"
FINGERPRINT = ("samsung/lineage_r8q/r8q:16/BP4A.251205.006/e8c0c141f5:"
               "userdebug/release-keys")


def pad(n: int) -> int:
    return (n + PAGE_SIZE - 1) // PAGE_SIZE * PAGE_SIZE


def main() -> None:
    root = pathlib.Path(__file__).resolve().parents[1]
    ap = argparse.ArgumentParser()
    ap.add_argument("--image", default=str(
        root / "artifacts/recovery-omamobile-stable-all-final.img"))
    ap.add_argument("--allow-other-kernel", action="store_true",
                    help="do not require the original reference section hashes")
    ap.add_argument("--expected-sha256")
    ap.add_argument("--expected-kernel-sha256")
    ap.add_argument("--expected-ramdisk-sha256")
    ap.add_argument("--expected-dtb-sha256")
    args = ap.parse_args()
    p = pathlib.Path(args.image)
    data = p.read_bytes()
    sha = hashlib.sha256(data).hexdigest()
    if len(data) != PARTITION_SIZE:
        raise SystemExit(f"bad image size: {len(data)}")
    h = dict(zip(KEYS, struct.unpack(FMT, data[:HDR_LEN])))
    checks = {
        "magic": h["magic"] == b"ANDROID!",
        "header version 2": h["hv"] == 2,
        "page size 4096": h["ps"] == PAGE_SIZE,
        "header size 1660": h["hs"] == HDR_LEN,
        "kernel addr 0x8000": h["ka"] == 0x8000,
        "ramdisk addr 0x1000000": h["ra"] == 0x1000000,
        "tags addr 0x100": h["ta"] == 0x100,
        "dtb addr 0x1f00000": h["da"] == 0x1f00000,
        "cmdline": h["cmdline"].rstrip(b"\0").decode(errors="replace") == REF_CMDLINE,
        "os version": h["os"] == 536871338,
    }
    ps = h["ps"]
    if ps != PAGE_SIZE:
        raise SystemExit("unsupported page size")
    ko = pad(HDR_LEN)
    k = data[ko:ko + h["ks"]]
    ro = pad(ko + h["ks"])
    r = data[ro:ro + h["rs"]]
    do = pad(ro + h["rs"])
    d = data[do:do + h["ds"]]
    checks["section layout"] = (
        len(k) == h["ks"] and len(r) == h["rs"] and len(d) == h["ds"]
        and ko + pad(h["ks"]) == ro and ro + pad(h["rs"]) == do
        and do + pad(h["ds"]) <= PARTITION_SIZE - 65536)
    hashes = {
        "kernel": hashlib.sha256(k).hexdigest(),
        "ramdisk": hashlib.sha256(r).hexdigest(),
        "dtb": hashlib.sha256(d).hexdigest(),
    }
    is_ref = p.resolve() == (
        root / "artifacts/recovery-omamobile-stable-all-final.img").resolve()
    if not args.allow_other_kernel:
        checks["kernel hash"] = hashes["kernel"] == REF_KERNEL
        checks["ramdisk hash"] = hashes["ramdisk"] == REF_RAMDISK
        checks["dtb hash"] = hashes["dtb"] == REF_DTB
        checks["reference sha256"] = sha == REF_SHA
    elif is_ref:
        checks["reference sha256"] = sha == REF_SHA
    for name, want, got in (
        ("expected sha256", args.expected_sha256, sha),
        ("expected kernel sha256", args.expected_kernel_sha256, hashes["kernel"]),
        ("expected ramdisk sha256", args.expected_ramdisk_sha256, hashes["ramdisk"]),
        ("expected dtb sha256", args.expected_dtb_sha256, hashes["dtb"]),
    ):
        if want:
            checks[name] = want.lower() == got
    info = subprocess.check_output(
        [sys.executable, str(root / "tools/avbtool.py"), "info_image",
         "--image", str(p)], text=True)
    original_size = ko + pad(h["ks"]) + pad(h["rs"]) + pad(h["ds"])
    footer_checks = {
        "footer image size": re.search(r"Image size:\s+(\d+) bytes", info),
        "footer original size": re.search(
            r"Original image size:\s+(\d+) bytes", info),
        "footer algorithm": re.search(r"Algorithm:\s+SHA256_RSA4096\b", info),
        "footer rollback index": re.search(
            r"Rollback Index:\s+1796083200\b", info),
        "footer partition": re.search(r"Partition Name:\s+recovery\b", info),
        "footer salt": re.search(rf"Salt:\s+{SALT}\b", info),
        "footer fingerprint": FINGERPRINT in info,
    }
    checks["footer image size"] = bool(
        footer_checks["footer image size"]
        and int(footer_checks["footer image size"].group(1)) == PARTITION_SIZE)
    checks["footer original size"] = bool(
        footer_checks["footer original size"]
        and int(footer_checks["footer original size"].group(1)) == original_size)
    for key in ("footer algorithm", "footer rollback index",
                "footer partition", "footer salt", "footer fingerprint"):
        checks[key] = bool(footer_checks[key])
    failed = [k for k, v in checks.items() if not v]
    print(f"image={p} sha256={sha} kernel={hashes['kernel']} "
          f"ramdisk={hashes['ramdisk']} dtb={hashes['dtb']} "
          f"original_size={original_size}")
    if failed:
        print("FAILED: " + ", ".join(failed), file=sys.stderr)
        sys.exit(1)
    print("boot image verification: OK")


if __name__ == "__main__":
    main()
