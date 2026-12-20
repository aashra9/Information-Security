#!/usr/bin/env bash
# Lab 2: Schnorr identification, all in one python run.
# Run from this directory: ./lab-02.sh
set -euo pipefail

python3 - <<'EOF'
import secrets

# a small safe-prime-ish group for the demo (RFC 3526 style, but tiny)
p = 23   # prime
q = 11   # prime, q | p-1  (22 = 2 * 11)
g = 2    # generator of the order-q subgroup: 2^11 = 1 mod 23
assert pow(g, q, p) == 1

x = secrets.randbelow(q - 1) + 1     # the secret witness
h = pow(g, x, p)                     # the public key
print(f"x = {x} (secret), h = g^x = {h} (public)")

# --- the protocol ---
r = secrets.randbelow(q)
t = pow(g, r, p)
c = secrets.randbelow(q)             # verifier's challenge
s = (r + c * x) % q
print("accepts:", pow(g, s, p) == t * pow(h, c, p) % p)

# --- extractor: two responses to the same t reveal x ---
c2 = (c + 1) % q
s2 = (r + c2 * x) % q
x_recovered = (s - s2) * pow(c - c2, -1, q) % q
print("extracted x:", x_recovered, "== x:", x_recovered == x)

# --- simulator: pick s and c first, then t follows ---
s_sim, c_sim = secrets.randbelow(q), secrets.randbelow(q)
t_sim = pow(g, s_sim, p) * pow(pow(h, c_sim, p), -1, p) % p
print("simulated transcript accepts:", pow(g, s_sim, p) == t_sim * pow(h, c_sim, p) % p)

# --- Fiat-Shamir: c = H(t || h) ---
import hashlib
def H(*parts):
    return int.from_bytes(hashlib.sha256(b"".join(parts)).digest(), "big") % q
r = secrets.randbelow(q); t = pow(g, r, p)
c = H(t.to_bytes(1, "big"), h.to_bytes(1, "big"))
s = (r + c * x) % q
print("non-interactive verifies:", pow(g, s, p) == t * pow(h, c, p) % p)
EOF
