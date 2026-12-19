#!/usr/bin/env bash
# Lab 2: hashing from the shell.
# Run from this directory: ./lab-02.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

printf 'hello' > "$tmp/a.txt"
printf 'hellp' > "$tmp/b.txt"

echo "== SHA-256 of two nearly identical files =="
shasum -a 256 "$tmp/a.txt" "$tmp/b.txt"
echo "(one byte of difference, completely different digests)"

echo
echo "== the same digest via openssl =="
openssl dgst -sha256 "$tmp/a.txt"

echo
echo "== digests are fixed-size regardless of the input =="
head -c 100000 /dev/zero > "$tmp/big.bin"
for f in a.txt big.bin; do
    printf '%-8s %s bytes -> ' "$f" "$(stat -f%z "$tmp/$f" 2>/dev/null || stat -c%s "$tmp/$f")"
    shasum -a 256 "$tmp/$f" | cut -d' ' -f1
done

echo
echo "== hex and base64 renditions of the same digest =="
printf 'hello' | openssl dgst -sha256 -binary | xxd -p
printf 'hello' | openssl dgst -sha256 -binary | base64
