#!/usr/bin/env bash
# Lab 16: OpenSSH keys, config, and known_hosts.
# Run from this directory: ./lab-16.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== 1. a throwaway key pair =="
ssh-keygen -t ed25519 -N '' -C 'lab@example' -f "$tmp/id_ed25519" >/dev/null
cat "$tmp/id_ed25519.pub"
ssh-keygen -l -f "$tmp/id_ed25519.pub"

echo
echo "== 2. the private key derives the same public key =="
if diff <(ssh-keygen -y -f "$tmp/id_ed25519" | cut -d' ' -f1,2) \
        <(cut -d' ' -f1,2 "$tmp/id_ed25519.pub") >/dev/null; then
    echo "match"
else
    echo "MISMATCH"
fi

echo
echo "== 3. effective config for a host block =="
cat > "$tmp/config" <<'EOF'
Host webserver
  HostName 192.0.2.10
  User alice
  Port 2222

Host *
  ServerAliveInterval 30
EOF
ssh -F "$tmp/config" -G webserver | grep -Ei '^(hostname|user|port|serveraliveinterval) '

echo
echo "== 4. known_hosts, plain and hashed =="
ssh-keygen -t ed25519 -N '' -f "$tmp/hostkey" >/dev/null
echo "example.com $(cut -d' ' -f1,2 "$tmp/hostkey.pub")" > "$tmp/known_hosts"
ssh-keygen -F example.com -f "$tmp/known_hosts" | head -1
ssh-keygen -H -f "$tmp/known_hosts" >/dev/null 2>&1 || true
echo "after hashing: $(cut -d' ' -f1 "$tmp/known_hosts")"
ssh-keygen -F example.com -f "$tmp/known_hosts" | head -1
