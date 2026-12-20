#!/usr/bin/env bash
# Lab 2: a Merkle tree of files from the shell.
# Run from this directory: ./lab-02.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for i in 1 2 3 4; do
    printf 'certificate %d' "$i" > "$tmp/c$i.txt"
done

echo "== leaf hashes =="
for i in 1 2 3 4; do
    printf 'c%d: %s\n' "$i" "$(shasum -a 256 "$tmp/c$i.txt" | cut -d' ' -f1)"
done

echo
echo "== combine pairwise up to the root =="
h1=$(shasum -a 256 "$tmp/c1.txt" | cut -d' ' -f1)
h2=$(shasum -a 256 "$tmp/c2.txt" | cut -d' ' -f1)
h3=$(shasum -a 256 "$tmp/c3.txt" | cut -d' ' -f1)
h4=$(shasum -a 256 "$tmp/c4.txt" | cut -d' ' -f1)

p12=$(printf '%s%s' "$h1" "$h2" | shasum -a 256 | cut -d' ' -f1)
p34=$(printf '%s%s' "$h3" "$h4" | shasum -a 256 | cut -d' ' -f1)
root=$(printf '%s%s' "$p12" "$p34" | shasum -a 256 | cut -d' ' -f1)
echo "root: $root"

echo
echo "== tamper with c3 and recompute =="
printf 'certificate 3 (forged)' > "$tmp/c3.txt"
h3=$(shasum -a 256 "$tmp/c3.txt" | cut -d' ' -f1)
p34=$(printf '%s%s' "$h3" "$h4" | shasum -a 256 | cut -d' ' -f1)
root2=$(printf '%s%s' "$p12" "$p34" | shasum -a 256 | cut -d' ' -f1)
echo "new root: $root2"
[ "$root" != "$root2" ] && echo "root changed: tampering detected"
