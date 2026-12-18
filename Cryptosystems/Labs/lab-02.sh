#!/usr/bin/env bash
# Lab 2: block cipher modes with openssl.
# Run from this directory: ./lab-02.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

key=$(openssl rand -hex 32)
iv=$(openssl rand -hex 16)

# Four identical 16-byte blocks: the structure ECB cannot hide.
printf 'YELLOW SUBMARINE%.0s' 1 2 3 4 > "$tmp/pattern.txt"

echo "== ECB: identical blocks become identical ciphertext =="
openssl enc -aes-256-ecb -K "$key" -nosalt -in "$tmp/pattern.txt" \
    | xxd -p -c 16 | sort | uniq -c

echo
echo "== CBC: identical blocks are chained, all ciphertexts differ =="
openssl enc -aes-256-cbc -K "$key" -iv "$iv" -nosalt -in "$tmp/pattern.txt" \
    | xxd -p -c 16 | sort | uniq -c

echo
echo "== Round trip: decrypting CBC with the same key and IV =="
openssl enc -aes-256-cbc -K "$key" -iv "$iv" -nosalt -in "$tmp/pattern.txt" > "$tmp/pattern.enc"
openssl enc -d -aes-256-cbc -K "$key" -iv "$iv" -nosalt -in "$tmp/pattern.enc"
echo
