#!/usr/bin/env bash
# Lab 1: build a root CA and sign a server certificate with openssl.
# Run from this directory: ./lab-01.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/root.cnf" <<'EOF'
[req]
distinguished_name = dn
prompt = no
x509_extensions = v3_ca

[dn]
CN = Lab Root CA
O = InfoSec Lab

[v3_ca]
basicConstraints = critical,CA:TRUE
keyUsage = critical,keyCertSign,cRLSign
EOF

cat > "$tmp/server.ext" <<'EOF'
basicConstraints = critical,CA:FALSE
keyUsage = critical,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:localhost,IP:127.0.0.1
EOF

echo "== 1. root CA =="
"$OPENSSL" genrsa -out "$tmp/root.key" 2048 2>/dev/null
"$OPENSSL" req -x509 -new -key "$tmp/root.key" -days 3650 \
    -config "$tmp/root.cnf" -out "$tmp/root.crt"

echo "== 2. server key and CSR =="
"$OPENSSL" genrsa -out "$tmp/server.key" 2048 2>/dev/null
"$OPENSSL" req -new -key "$tmp/server.key" -subj "/CN=localhost/O=InfoSec Lab" \
    -out "$tmp/server.csr"

echo "== 3. sign the CSR with the root CA =="
"$OPENSSL" x509 -req -in "$tmp/server.csr" -CA "$tmp/root.crt" -CAkey "$tmp/root.key" \
    -CAcreateserial -days 90 -extfile "$tmp/server.ext" -out "$tmp/server.crt"

echo "== 4. verify the chain =="
"$OPENSSL" verify -CAfile "$tmp/root.crt" "$tmp/server.crt"

echo
echo "== 5. inspect the server certificate =="
"$OPENSSL" x509 -in "$tmp/server.crt" -noout -subject -issuer -dates
# -text works with both OpenSSL and LibreSSL (LibreSSL lacks -ext)
"$OPENSSL" x509 -in "$tmp/server.crt" -noout -text | grep -A1 'Subject Alternative Name'
