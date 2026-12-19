#!/usr/bin/env bash
# Lab 11: SoftHSM walkthrough.
# Run from this directory: ./lab-11.sh
set -euo pipefail

if command -v softhsm2-util >/dev/null && command -v pkcs11-tool >/dev/null; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    export SOFTHSM2_CONF="$tmp/softhsm2.conf"

    cat > "$SOFTHSM2_CONF" <<EOF
directories.tokendir = $tmp/tokens
objectstore.backend = file
log.level = ERROR
EOF
    mkdir -p "$tmp/tokens"

    echo "== create a token =="
    softhsm2-util --init-token --free --label lab --pin 1234 --so-pin 123456
    softhsm2-util --show-slots | head -12

    module=$(find /usr /opt/homebrew -name 'libsofthsm2.so' 2>/dev/null | head -1 || true)
    if [ -n "$module" ]; then
        echo
        echo "== generate a key pair on the token ($module) =="
        pkcs11-tool --module "$module" -l --pin 1234 \
            --keypairgen --key-type rsa:2048 --label lab-key
        pkcs11-tool --module "$module" -l --pin 1234 -O
    fi
else
    echo "(softhsm2-util / pkcs11-tool not installed: skipping)" 
    echo "  macOS: brew install softhsm opensc"
    echo "  Debian/Ubuntu: apt install softhsm2 opensc"
fi
