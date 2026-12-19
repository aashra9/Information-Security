#!/usr/bin/env bash
# Lab 10: oqs-provider walkthrough.
# Run from this directory: ./lab-10.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

if ! command -v "$OPENSSL" >/dev/null; then
    echo "openssl not found; set OPENSSL=/path/to/openssl" >&2
    exit 0
fi

echo "== providers loaded by default =="
"$OPENSSL" list -providers 2>/dev/null || true

echo
echo "== a few available algorithms =="
"$OPENSSL" list -digest-algorithms 2>/dev/null | grep -iE 'sha256|shake' | head -5 || true
"$OPENSSL" list -kem-algorithms 2>/dev/null | head -5 || true

echo
if "$OPENSSL" list -providers -provider oqsprovider >/dev/null 2>&1; then
    echo "== oqs-provider is available =="
    "$OPENSSL" list -kem-algorithms -provider oqsprovider -provider default | head -8
else
    echo "(oqs-provider not installed: skipping the PQ part)"
    echo "  build it against liboqs and OpenSSL 3 (see the Tools chapter)"
fi
