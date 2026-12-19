#!/usr/bin/env bash
# Lab 2: produce certificates that fail each validation check.
# Run from this directory: ./lab-02.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/ca.cnf" <<'EOF'
[req]
distinguished_name = dn
prompt = no
x509_extensions = v3_ca

[dn]
CN = Validation CA

[v3_ca]
basicConstraints = critical,CA:TRUE
EOF

"$OPENSSL" genrsa -out "$tmp/ca.key" 2048 2>/dev/null
"$OPENSSL" req -x509 -new -key "$tmp/ca.key" -days 3650 -config "$tmp/ca.cnf" -out "$tmp/ca.crt"
"$OPENSSL" genrsa -out "$tmp/srv.key" 2048 2>/dev/null

sign() {  # sign <cn> <san> <name>
    "$OPENSSL" req -new -key "$tmp/srv.key" -subj "/CN=$1" -out "$tmp/$3.csr" 2>/dev/null
    printf 'subjectAltName=%s\nbasicConstraints=CA:FALSE\n' "$2" > "$tmp/$3.ext"
    "$OPENSSL" x509 -req -in "$tmp/$3.csr" -CA "$tmp/ca.crt" -CAkey "$tmp/ca.key" \
        -CAcreateserial -days 1 -extfile "$tmp/$3.ext" -out "$tmp/$3.crt" 2>/dev/null
}

sign localhost "DNS:localhost" good
sign other.example "DNS:other.example" mismatch

echo "== 1. trusted issuer, good hostname =="
"$OPENSSL" verify -CAfile "$tmp/ca.crt" "$tmp/good.crt" || true

echo
echo "== 2. wrong CA: the issuer is not trusted =="
"$OPENSSL" genrsa -out "$tmp/other.key" 2048 2>/dev/null
"$OPENSSL" req -x509 -new -key "$tmp/other.key" -days 1 -subj "/CN=Some Other CA" -out "$tmp/other-ca.crt" 2>/dev/null
"$OPENSSL" verify -CAfile "$tmp/other-ca.crt" "$tmp/good.crt" || true

echo
echo "== 3. expired: the same chain checked in the future =="
future=$(python3 -c 'import time; print(int(time.time()) + 10*365*86400)')
"$OPENSSL" verify -attime "$future" -CAfile "$tmp/ca.crt" "$tmp/good.crt" || true

echo
echo "== 4. hostname mismatch =="
"$OPENSSL" verify -CAfile "$tmp/ca.crt" "$tmp/mismatch.crt" || true
"$OPENSSL" x509 -in "$tmp/mismatch.crt" -noout -text | grep -A1 'Subject Alternative Name' || true
echo "The chain is fine, but a client connecting to 'localhost'"
echo "would reject this certificate: the SAN does not match."
