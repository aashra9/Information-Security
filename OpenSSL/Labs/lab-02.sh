#!/usr/bin/env bash
# Lab 2: RSA keys, signatures and public-key encryption with openssl.
# Run from this directory: ./lab-02.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

printf 'the message to sign' > "$tmp/msg.txt"

echo "== 1. key pair =="
"$OPENSSL" genrsa -out "$tmp/key.pem" 2048 2>/dev/null
"$OPENSSL" rsa -in "$tmp/key.pem" -pubout -out "$tmp/pub.pem" 2>/dev/null
head -1 "$tmp/pub.pem"

echo
echo "== 2. sign and verify =="
"$OPENSSL" dgst -sha256 -sign "$tmp/key.pem" -out "$tmp/sig.bin" "$tmp/msg.txt"
"$OPENSSL" dgst -sha256 -verify "$tmp/pub.pem" -signature "$tmp/sig.bin" "$tmp/msg.txt"

echo
echo "== 2b. tamper with one byte and verify again =="
sed 's/message/message!/' "$tmp/msg.txt" > "$tmp/tampered.txt"
"$OPENSSL" dgst -sha256 -verify "$tmp/pub.pem" -signature "$tmp/sig.bin" "$tmp/tampered.txt" || true

echo
echo "== 3. encrypt with the public key, decrypt with the private key =="
"$OPENSSL" pkeyutl -encrypt -pubin -inkey "$tmp/pub.pem" -in "$tmp/msg.txt" -out "$tmp/enc.bin"
"$OPENSSL" pkeyutl -decrypt -inkey "$tmp/key.pem" -in "$tmp/enc.bin"
echo
