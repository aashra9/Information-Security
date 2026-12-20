#!/usr/bin/env bash
# Lab 1: demonstrate confidentiality, integrity and availability locally.
# Run from this directory: ./lab-01.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== confidentiality: file permissions =="
printf 'top secret' > "$tmp/secret.txt"
chmod 600 "$tmp/secret.txt"
ls -l "$tmp/secret.txt"
echo "(600: only the owner may read or write)"

echo
echo "== integrity: a digest detects modification =="
printf 'important data' > "$tmp/data.txt"
before=$(shasum -a 256 "$tmp/data.txt" | cut -d' ' -f1)
printf 'important data (tampered)' > "$tmp/data.txt"
after=$(shasum -a 256 "$tmp/data.txt" | cut -d' ' -f1)
echo "before: $before"
echo "after : $after"
[ "$before" = "$after" ] && echo "no change detected" || echo "change detected"

echo
echo "== availability: a service that goes away =="
python3 -m http.server 0 --bind 127.0.0.1 > "$tmp/http.log" 2>&1 &
server=$!
trap 'kill $server 2>/dev/null || true; rm -rf "$tmp"' EXIT
sleep 0.5
port=$(grep -oE 'port [0-9]+' "$tmp/http.log" | awk '{print $2}' || true)
if [ -n "$port" ]; then
    code=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/" || true)
    echo "while running: HTTP $code"
fi
kill "$server" 2>/dev/null || true
wait "$server" 2>/dev/null || true
echo "after kill: connection refused -> availability lost"
