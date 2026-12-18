#!/usr/bin/env bash
# Lab 01: OpenSSL walkthrough.
# Run from this directory: ./lab-01.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

if ! command -v "$OPENSSL" >/dev/null; then
    echo "openssl not found; install it or set OPENSSL=/path/to/openssl" >&2
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

printf 'attack at dawn' > "$tmp/msg.txt"

echo "== digest and HMAC =="
"$OPENSSL" dgst -sha256 "$tmp/msg.txt"
"$OPENSSL" dgst -sha256 -hmac "shared secret" "$tmp/msg.txt"

echo
echo "== symmetric round trip =="
key=$("$OPENSSL" rand -hex 16)
iv=$("$OPENSSL" rand -hex 16)
"$OPENSSL" enc -aes-128-cbc -K "$key" -iv "$iv" -nosalt -in "$tmp/msg.txt" -out "$tmp/msg.enc"
"$OPENSSL" enc -d -aes-128-cbc -K "$key" -iv "$iv" -nosalt -in "$tmp/msg.enc"
echo

echo
echo "== key, certificate, verification =="
"$OPENSSL" genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$tmp/key.pem" 2>/dev/null
"$OPENSSL" req -x509 -new -key "$tmp/key.pem" -days 1 \
    -subj "/CN=localhost" -out "$tmp/cert.pem" 2>/dev/null
"$OPENSSL" x509 -in "$tmp/cert.pem" -noout -subject -dates
"$OPENSSL" verify -CAfile "$tmp/cert.pem" "$tmp/cert.pem"
