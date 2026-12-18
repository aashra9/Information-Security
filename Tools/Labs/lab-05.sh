#!/usr/bin/env bash
# Lab 05: Smallstep walkthrough.
# Run from this directory: ./lab-05.sh
set -euo pipefail

if ! command -v step >/dev/null; then
    echo "(step not installed: showing what the commands would be)"
    cat <<'EOF'
  step crypto keypair server.pub server.key --kty EC --curve P-256 --no-password --insecure
  step certificate create localhost server.crt server.key \
      --profile self-signed --not-after 24h --san localhost --insecure
  step certificate inspect server.crt --short
  step crypto hash --alg sha256 password.txt
  step crypto hash compare --alg sha256 password.txt password.sha256
EOF
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

echo "== key pair =="
step crypto keypair server.pub server.key --kty EC --curve P-256 --no-password --insecure

echo
echo "== a short-lived self-signed certificate =="
step certificate create localhost server.crt server.key \
    --profile self-signed --not-after 24h --san localhost --insecure
step certificate inspect server.crt --short

echo
echo "== hashing a password =="
printf 'correct horse battery staple' > password.txt
step crypto hash --alg sha256 password.txt > password.sha256
step crypto hash compare --alg sha256 password.txt password.sha256
