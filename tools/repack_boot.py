#!/usr/bin/env python3
"""Build an ABL-safe Android boot image v2 for the r8q recovery partition.

The reference image in artifacts/ is the source of truth for every header
field except section sizes and the image id: page size, load addresses,
cmdline, OS version, header version and AVB footer parameters are copied
verbatim. Only kernel, DTB and (optionally) the switch-root ramdisk change.

Usage:
  tools/repack_boot.py --kernel Image [--dtb boot/sm8250-samsung-r8q.dtb]
      [--ramdisk boot/ramdisk.cpio.gz] --key keys/avb.pem --output out.img

Without --key a fresh RSA-4096 key is generated at keys/avb.pem if missing.
"""
import argparse
import hashlib
import pathlib
import struct
import subprocess
import sys
import tempfile

HEADER_FMT = "<8s10I16s512s32s1024sIQIIQ"
HEADER_LEN = 1660
PAGE_SIZE = 4096
KERNEL_ADDR = 0x00008000
RAMDISK_ADDR = 0x01000000
TAGS_ADDR = 0x00000100
DTB_ADDR = 0x01F00000
HEADER_VERSION = 2
CMDLINE = (
    b"console=tty0 console=ttyGS0 consoleblank=0 clk_ignore_unused "
    b"pd_ignore_unused panic=10 softlockup_panic=1 rdinit=/init efi=noruntime"
)
PARTITION_SIZE = 82694144
PARTITION_NAME = "recovery"
SALT = "c87c8f874194bd7fde350e71426ac253760df3146460905df3fc630afc2a0322"
ROLLBACK_INDEX = 1796083200
FINGERPRINT = (
    "samsung/lineage_r8q/r8q:16/BP4A.251205.006/e8c0c141f5:"
    "userdebug/release-keys"
)
HEADER_KEYS = [
    "magic", "ks", "ka", "rs", "ra", "ss", "sa", "ta", "ps", "hv", "os",
    "name", "cmdline", "id", "extra", "rt", "ro", "hs", "ds", "da",
]


def pad(data: bytes, page: int = PAGE_SIZE) -> bytes:
    rem = len(data) % page
    return data if rem == 0 else data + b"\x00" * (page - rem)


def parse_header(data: bytes) -> dict:
    if len(data) < HEADER_LEN:
        raise SystemExit("image is shorter than the boot header")
    return dict(zip(HEADER_KEYS, struct.unpack(HEADER_FMT, data[:HEADER_LEN])))


def unpack_sections(data: bytes, h: dict):
    ps = h["ps"]
    if h["magic"] != b"ANDROID!" or h["hv"] != HEADER_VERSION or ps != PAGE_SIZE:
        raise SystemExit("template is not an Android boot image v2, page size 4096")
    if h["ka"] != KERNEL_ADDR or h["ra"] != RAMDISK_ADDR:
        raise SystemExit("template load addresses differ from the ABL reference")
    if h["ta"] != TAGS_ADDR or h["da"] != DTB_ADDR:
        raise SystemExit("template tags/DTB addresses differ from the ABL reference")
    if h["hs"] != HEADER_LEN:
        raise SystemExit(f"unexpected header_size {h['hs']}")
    if h["cmdline"].rstrip(b"\x00") != CMDLINE:
        raise SystemExit("template cmdline differs from the r8q reference")
    o = ps
    kernel = data[o:o + h["ks"]]
    o = (o + h["ks"] + ps - 1) // ps * ps
    ramdisk = data[o:o + h["rs"]]
    o = (o + h["rs"] + ps - 1) // ps * ps
    dtb = data[o:o + h["ds"]]
    if len(kernel) != h["ks"] or len(ramdisk) != h["rs"] or len(dtb) != h["ds"]:
        raise SystemExit("template is truncated or has a bad section layout")
    return kernel, ramdisk, dtb


def image_id(kernel: bytes, ramdisk: bytes, dtb: bytes) -> bytes:
    sha = hashlib.sha1()
    for blob in (kernel, ramdisk, b"", b"", dtb):
        sha.update(blob)
        sha.update(struct.pack("<I", len(blob)))
    return sha.digest().ljust(32, b"\x00")


def ensure_key(path: pathlib.Path) -> None:
    if path.exists():
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.check_call(["openssl", "genrsa", "-out", str(path), "4096"],
                          stderr=subprocess.DEVNULL)
    path.chmod(0o600)
    print(f"generated AVB key: {path}")


def main() -> None:
    root = pathlib.Path(__file__).resolve().parents[1]
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--template", default=str(
        root / "artifacts/recovery-omamobile-stable-all-final.img"))
    ap.add_argument("--kernel", required=True)
    ap.add_argument("--dtb", default=str(root / "boot/sm8250-samsung-r8q.dtb"))
    ap.add_argument("--ramdisk", default=str(root / "boot/ramdisk.cpio.gz"))
    ap.add_argument("--key", default=str(root / "keys/avb-rsa4096.pem"))
    ap.add_argument("--output", required=True)
    ap.add_argument("--avbtool", default=str(root / "tools/avbtool.py"))
    args = ap.parse_args()

    tpl_path = pathlib.Path(args.template)
    out_path = pathlib.Path(args.output)
    if out_path.resolve() == tpl_path.resolve():
        raise SystemExit("refusing to overwrite the reference template image")
    tpl = tpl_path.read_bytes()
    h = parse_header(tpl)
    old_kernel, old_ramdisk, old_dtb = unpack_sections(tpl, h)

    kernel = pathlib.Path(args.kernel).read_bytes()
    ramdisk = pathlib.Path(args.ramdisk).read_bytes()
    dtb = pathlib.Path(args.dtb).read_bytes()
    if not kernel:
        raise SystemExit("empty kernel Image")
    if dtb[:4] != b"\xd0\x0d\xfe\xed":
        raise SystemExit("DTB does not start with the flat FDT magic d00dfeed")
    if ramdisk[:2] != b"\x1f\x8b":
        raise SystemExit("ramdisk is not a gzip archive")
    if ramdisk != old_ramdisk:
        print("warning: ramdisk differs from the reference ramdisk", file=sys.stderr)

    new_id = image_id(kernel, ramdisk, dtb)
    fields = dict(h)
    fields.update(ks=len(kernel), rs=len(ramdisk), ds=len(dtb), id=new_id)
    values = [fields[k] for k in HEADER_KEYS]
    header = struct.pack(HEADER_FMT, *values)
    if len(header) != HEADER_LEN:
        raise SystemExit("internal header length error")
    unsigned = (pad(header) + pad(kernel) + pad(ramdisk) + pad(dtb))
    if len(unsigned) + 65536 > PARTITION_SIZE:
        raise SystemExit(
            f"unsigned image {len(unsigned)} does not fit recovery partition "
            f"{PARTITION_SIZE}")
    print(f"kernel={len(kernel)} ramdisk={len(ramdisk)} dtb={len(dtb)} "
          f"unsigned={len(unsigned)}")
    print(f"kernel_sha256={hashlib.sha256(kernel).hexdigest()}")
    print(f"dtb_sha256={hashlib.sha256(dtb).hexdigest()}")

    ensure_key(pathlib.Path(args.key))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="r8q-boot-") as td:
        tmp = pathlib.Path(td) / "recovery.img"
        tmp.write_bytes(unsigned)
        subprocess.check_call([
            sys.executable, args.avbtool, "add_hash_footer",
            "--image", str(tmp),
            "--partition_size", str(PARTITION_SIZE),
            "--partition_name", PARTITION_NAME,
            "--algorithm", "SHA256_RSA4096",
            "--key", args.key,
            "--salt", SALT,
            "--rollback_index", str(ROLLBACK_INDEX),
            "--prop", f"com.android.build.recovery.fingerprint:{FINGERPRINT}",
        ])
        final = tmp.read_bytes()
        if len(final) != PARTITION_SIZE:
            raise SystemExit(f"signed size {len(final)} != {PARTITION_SIZE}")
        final_h = parse_header(final)
        for k in ("magic", "ka", "ra", "ss", "sa", "ta", "ps", "hv", "os",
                  "name", "cmdline", "extra", "rt", "ro", "hs", "da"):
            if final_h[k] != h[k]:
                raise SystemExit(f"header field {k} changed")
        subprocess.check_call([sys.executable, args.avbtool, "verify_image",
                               "--image", str(tmp), "--key", args.key],
                              stdout=subprocess.DEVNULL)
    out_path.write_bytes(final)
    print(f"signed={len(final)} sha256={hashlib.sha256(final).hexdigest()}")


if __name__ == "__main__":
    main()
