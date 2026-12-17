# Boot images and stock ABL contract

The r8q boots Linux from the `recovery` partition (`/dev/sda24`, 82694144
bytes) under stock Samsung ABL. Never flash these images to `boot`
(`/dev/sda23`): it is smaller and uses a different boot path.

## Tracked images

| Image | Purpose | SHA-256 |
| --- | --- | --- |
| `artifacts/recovery-omamobile-binfmt-20261217.img` | Current boot image: binfmt kernel + auto-repair ramdisk + stock 587 MHz modules | `5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422` |
| `artifacts/recovery-omamobile-stable-all-final.img` | Known-good fallback / rebuild template | `b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4` |

Both are Android boot image v2 files with the fixed header contract copied
from the working LineageOS-derived recovery template:

| Field | Required value |
| --- | --- |
| Magic / header version | `ANDROID!` / `2` |
| Page size / header size | `4096` / `1660` |
| Kernel / ramdisk load address | `0x00008000` / `0x01000000` |
| Tags / DTB address | `0x00000100` / `0x01F00000` |
| OS version | `536871338` (`0x200001AA`) |
| `cmdline` | `console=tty0 console=ttyGS0 consoleblank=0 clk_ignore_unused pd_ignore_unused panic=10 softlockup_panic=1 rdinit=/init efi=noruntime` |
| Partition | `recovery`, `82694144` bytes |
| AVB | `add_hash_footer`, `SHA256_RSA4096`, rollback index `1796083200`, salt `c87c8f874194bd7fde350e71426ac253760df3146460905df3fc630afc2a0322`, fingerprint `samsung/lineage_r8q/r8q:16/BP4A.251205.006/e8c0c141f5:userdebug/release-keys` |

Sections are page-aligned in order: header at `0x1000`, kernel, ramdisk, DTB,
then AVB footer up to 82694144 bytes. `AVB original image size` is computed
from the padded section lengths: `47120384` for the stable fallback and
`48758784` for the current binfmt image. The bootloader is unlocked
(`verifiedbootstate=orange`); the local RSA-4096 key only creates a valid hash
footer and need not be Samsung-trusted. The original reference key is not in
the repository; `scripts/gen-avb-key.sh` generates a fresh `keys/` key.

## Ramdisks and init

Reference stable (`ramdisk.cpio.gz`, 1051849 bytes, SHA-256 `3f00910b...`,
source `init` 4452 bytes `7749e354...`): gzipped newc CPIO with BusyBox,
device nodes, mount points and `/init`; `/init` finds GPT `userdata`, mounts
ext4 and `exec switch_root`s into `/usr/lib/systemd/systemd`, with NCM gadget
and telnet fallback on failure. `ramdisk-files.txt` lists entries.

Current auto-repair (`ramdisk-auto.cpio.gz`, 2556916 bytes, SHA-256
`4e99515c...`, source `auto_init` 5698 bytes `73b8d8fa...`): same layout plus
`/usr/bin/e2fsck` and libs; `auto_init` creates `/tmp` and `/mnt/esp` first,
checks ext4 superblock `state` at offset `1082` (`1`=clean) and `feature_incompat`
at offset `1120` (recover bit `4`), runs `e2fsck -p` then fallback `e2fsck -f -y`
only when dirty, logs to `/tmp/auto-fsck.log` and best-effort to ESP
`/logs/auto-fsck.txt`, then mounts and switch_roots. This is the ramdisk
embedded in `recovery-omamobile-binfmt-20261217.img`.

Emergency rescue (`ramdisk-rescue.cpio.gz`, 2716877 bytes, SHA-256
`310315cc...`, source `rescue_init` 3719 bytes `b5f5ca3a...`): runs offline
`e2fsck -f -y` (up to 3 passes, debugfs rmdir fallback for the known stale
mesa cache dir), enables `has_journal` with `tune2fs -J size=64`, re-runs fsck,
writes `/root/rescue-fsck.log`, verifies `/root/recovery-auto-20261216.img`
SHA-256 `0865fa91...` (FIXED2 auto image), restores it to `/dev/sda24` and
reboots; on failure exposes NCM gadget/telnet. To use rescue with the current
binfmt image, copy `artifacts/recovery-omamobile-binfmt-20261217.img` to
`/root/recovery-auto-20261216.img` and replace the embedded SHA-256 in a copy
of `rescue_init` before rebuilding the ramdisk.

## Rebuilding

```sh
scripts/gen-avb-key.sh
scripts/build-bootimg.sh build/kernel-out/Image \
    build/kernel-out/sm8250-samsung-r8q.dtb build/recovery.img
# or current binfmt + auto-repair layout:
BOOT_RAMDISK=boot/ramdisk-auto.cpio.gz scripts/build-bootimg.sh \
    build/kernel-out/Image build/kernel-out/sm8250-samsung-r8q.dtb \
    build/recovery-binfmt.img
python3 tools/verify_boot_image.py --image build/recovery-binfmt.img --allow-other-kernel
```

`tools/repack_boot.py` copies every template header field except section sizes
and image id, enforces cmdline/addresses, validates gzip ramdisk, and signs the
AVB hash footer with `tools/avbtool.py`. Rebuilding the current binfmt image
with a fresh key and the exact kernel/ramdisk/DTB gives a byte-identical
unsigned prefix (`48758784` bytes); only the AVB public key/signature differs.
For a running system, `scripts/flash-recovery.sh` backs up `/dev/sda24`, checks
magic/size, writes with `conv=fsync`, and compares readback SHA-256.
