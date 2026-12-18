#!/usr/bin/env bash
# Lab 1: digests, MACs and symmetric encryption with openssl.
# Run from this directory: ./lab-01.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

msg="attack at dawn"

echo "== SHA-256 digest =="
printf '%s' "$msg" | "$OPENSSL" dgst -sha256

echo
echo "== HMAC-SHA256 (a keyed digest) =="
printf '%s' "$msg" | "$OPENSSL" dgst -sha256 -hmac "shared secret"

echo
echo "== AES-128-CBC with a raw key and IV =="
key=$("$OPENSSL" rand -hex 16)
iv=$("$OPENSSL" rand -hex 16)
ct=$(printf '%s' "$msg" | "$OPENSSL" enc -aes-128-cbc -K "$key" -iv "$iv" -nosalt | base64)
echo "ciphertext (base64): $ct"
printf '%s' "$ct" | base64 -d | "$OPENSSL" enc -d -aes-128-cbc -K "$key" -iv "$iv" -nosalt
echo

echo
echo "== password-based encryption (PBKDF2 derives key and IV) =="
printf '%s' "$msg" | "$OPENSSL" enc -aes-256-cbc -pbkdf2 -pass pass:hunter2 | base64
