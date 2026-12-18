#!/usr/bin/env bash
# Lab 09: liboqs walkthrough.
# Run from this directory: ./lab-09.sh
set -euo pipefail

echo "== is liboqs available? =="
# Look for a local build of liboqs, e.g. next to the repo or in /usr/local.
found=""
for dir in /usr/local /opt/homebrew "$HOME/liboqs" ../../liboqs; do
    if ls "$dir"/include/oqs/oqs.h >/dev/null 2>&1; then
        found=$dir
        break
    fi
done

if [ -n "$found" ]; then
    echo "liboqs headers found under $found"
else
    echo "(liboqs not built here: showing what the commands would be)"
    cat <<'EOF'
  git clone --depth 1 https://github.com/open-quantum-safe/liboqs
  cmake -S liboqs -B liboqs/build -DCMAKE_BUILD_TYPE=Release
  cmake --build liboqs/build -j
  ./liboqs/build/tests/test_kem ml_kem_768
EOF
fi

echo
echo "== the KEM interface in python (toy version with X25519) =="
python3 - <<'EOF'
import os
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import x25519
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

def keygen():
    sk = x25519.X25519PrivateKey.generate()
    return sk.public_key(), sk

def derive(shared):
    return HKDF(algorithm=hashes.SHA256(), length=32, salt=None,
                info=b"toy-kem").derive(shared)

def encaps(pk):
    eph = x25519.X25519PrivateKey.generate()
    ct = eph.public_key().public_bytes(
        serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    return ct, derive(eph.exchange(pk))

def decaps(sk, ct):
    peer = x25519.X25519PublicKey.from_public_bytes(ct)
    return derive(sk.exchange(peer))

pk, sk = keygen()
ct, ss = encaps(pk)
print("round trip ok:", decaps(sk, ct) == ss)
print("fresh ciphertext each time:", encaps(pk)[0] != ct)
EOF
