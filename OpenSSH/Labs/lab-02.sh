#!/usr/bin/env bash
# Lab 2: ssh config and known_hosts.
# Run from this directory: ./lab-02.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== 1. effective config for a host block =="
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
echo "== 2. a known_hosts entry =="
ssh-keygen -t ed25519 -N '' -f "$tmp/hostkey" >/dev/null
echo "example.com $(cut -d' ' -f1,2 "$tmp/hostkey.pub")" > "$tmp/known_hosts"
ssh-keygen -F example.com -f "$tmp/known_hosts"

echo
echo "== 3. hash the file, then look up again =="
ssh-keygen -H -f "$tmp/known_hosts" >/dev/null 2>&1 || true
cat "$tmp/known_hosts"
ssh-keygen -F example.com -f "$tmp/known_hosts"
