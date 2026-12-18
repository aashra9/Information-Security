#!/usr/bin/env bash
# Lab 1: SSH keys and fingerprints.
# Run from this directory: ./lab-01.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== generate an Ed25519 key pair (no passphrase) =="
ssh-keygen -t ed25519 -N '' -C 'lab@example' -f "$tmp/id_ed25519" >/dev/null

echo "== the public key line =="
cat "$tmp/id_ed25519.pub"

echo
echo "== fingerprint =="
ssh-keygen -l -f "$tmp/id_ed25519.pub"

echo
echo "== derive the public key from the private key =="
ssh-keygen -y -f "$tmp/id_ed25519"

echo
echo "== both agree? =="
if diff <(ssh-keygen -y -f "$tmp/id_ed25519" | cut -d' ' -f1,2) \
        <(cut -d' ' -f1,2 "$tmp/id_ed25519.pub") >/dev/null; then
    echo "match"
else
    echo "MISMATCH"
fi
