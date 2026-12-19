#!/usr/bin/env bash
# Lab 1: classical ciphers from the shell.
# Run from this directory: ./lab-01.sh
set -euo pipefail

alphabet=abcdefghijklmnopqrstuvwxyz

echo "== ROT13 with tr =="
# ROT13 is just the Caesar shift with k = 13 (its own inverse).
echo "wewillmeetatmidnight" | tr 'a-z' 'n-za-m'

echo
echo "== Brute force the Caesar cipher =="
# The notes' example: plaintext "wewillmeetatmidnight" shifted by 11.
ciphertext="HPHTWWXPPELEXTOYTRSE"
lower=$(printf '%s' "$ciphertext" | tr 'A-Z' 'a-z')
for k in $(seq 0 25); do
    rotated="${alphabet:$k}${alphabet:0:$k}"
    printf '%2d: %s\n' "$k" "$(printf '%s' "$lower" | tr 'a-z' "$rotated")"
done

echo
echo "== base64 is an encoding, not an encryption =="
# Anyone can decode it: never use it to protect data.
printf 'attack at dawn' | base64
printf 'YXR0YWNrIGF0IGRhd24=' | base64 -d
echo
