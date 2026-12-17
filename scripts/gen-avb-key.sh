#!/usr/bin/env bash
# Generate the local AVB RSA-4096 signing key used by tools/repack_boot.py.
# The key is not trusted by stock Samsung firmware; it only fills the AVB
# footer structure required by the recovery boot image. Keep it out of git
# (keys/ is ignored).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KEY="${1:-$ROOT/keys/avb-rsa4096.pem}"
if [ -e "$KEY" ]; then
    echo "key already exists: $KEY"
    exit 0
fi
mkdir -p "$(dirname "$KEY")"
(umask 077; openssl genrsa -out "$KEY" 4096 >/dev/null 2>&1)
chmod 600 "$KEY"
echo "generated $KEY"
