#!/usr/bin/env bash
# Lab 1: hybrid key exchange.
# Run from this directory: ./lab-01.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

echo "== a real X25519 exchange + HKDF combiner in python =="
python3 - <<'EOF'
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import x25519
from cryptography.hazmat.primitives.kdf.hkdf import HKDF
from cryptography.hazmat.primitives.serialization import Encoding, PublicFormat

def pub(pk):
    return pk.public_bytes(Encoding.Raw, PublicFormat.Raw)

alice, bob = x25519.X25519PrivateKey.generate(), x25519.X25519PrivateKey.generate()
ss_a = alice.exchange(bob.public_key())
ss_b = bob.exchange(alice.public_key())
assert ss_a == ss_b

# pretend the PQ KEM produced this secret
ss_pq = bytes(range(32))

def combine(ss_classical, ss_pq, transcript):
    return HKDF(algorithm=hashes.SHA256(), length=32, salt=None,
                info=b"hybrid" + transcript).derive(ss_classical + ss_pq)

k1 = combine(ss_a, ss_pq, pub(alice.public_key()) + pub(bob.public_key()))
k2 = combine(ss_b, ss_pq, pub(alice.public_key()) + pub(bob.public_key()))
print("both sides agree:", k1 == k2)
print("session key     :", k1.hex())
EOF

echo
if command -v "$OPENSSL" >/dev/null; then
    echo "== groups offered by this openssl =="
    "$OPENSSL" list -groups 2>/dev/null | head -12 || echo "(this openssl has no 'list -groups')"
else
    echo "(openssl not found; set OPENSSL=/path/to/openssl)"
fi
