#!/usr/bin/env bash
# Lab 1: watch a TLS handshake with openssl s_server / s_client.
# Run from this directory: ./lab-01.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

tmp=$(mktemp -d)
server_pid=""
cleanup() {
    if [ -n "$server_pid" ]; then
        kill "$server_pid" 2>/dev/null || true
        wait "$server_pid" 2>/dev/null || true
    fi
    rm -rf "$tmp"
}
trap cleanup EXIT

# throwaway certificate for the local server
"$OPENSSL" genrsa -out "$tmp/server.key" 2048 2>/dev/null
"$OPENSSL" req -x509 -new -key "$tmp/server.key" -days 1 \
    -subj "/CN=localhost" -out "$tmp/server.crt" 2>/dev/null

# pick a free port
port=$(python3 -c 'import socket
s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')

# -accept takes only a port here: LibreSSL's s_server rejects host:port.
"$OPENSSL" s_server -accept "$port" -cert "$tmp/server.crt" \
    -key "$tmp/server.key" -www >/dev/null 2>&1 &
server_pid=$!
sleep 0.5

for version in tls1_2 tls1_3; do
    echo "== client offering -$version =="
    out=$(echo | "$OPENSSL" s_client -connect "127.0.0.1:$port" -"$version" 2>/dev/null || true)
    if printf '%s' "$out" | grep -qE 'Protocol *:|New, TLSv'; then
        printf '%s\n' "$out" | grep -E 'Protocol|Cipher *:|Verification' | head -4
    else
        echo "($version not supported by this openssl build)"
    fi
    echo
done

echo "== server certificate as seen by the client =="
echo | "$OPENSSL" s_client -connect "127.0.0.1:$port" 2>/dev/null \
    | sed -n '/BEGIN CERTIFICATE/,/END CERTIFICATE/p' \
    | "$OPENSSL" x509 -noout -subject -issuer -dates
