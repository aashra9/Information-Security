#!/usr/bin/env bash
# Lab 2: certificate forensics with openssl.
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
CN = Forensics CA

[v3_ca]
basicConstraints = critical,CA:TRUE
keyUsage = critical,keyCertSign,cRLSign
EOF

"$OPENSSL" genrsa -out "$tmp/ca.key" 2048 2>/dev/null
"$OPENSSL" req -x509 -new -key "$tmp/ca.key" -days 3650 -config "$tmp/ca.cnf" -out "$tmp/ca.crt"

# a certificate that expired yesterday: -days counts from now, so use -startdate trick
# instead: sign with a very short lifetime and verify at a later time.
"$OPENSSL" genrsa -out "$tmp/srv.key" 2048 2>/dev/null
"$OPENSSL" req -new -key "$tmp/srv.key" -subj "/CN=localhost" -out "$tmp/srv.csr"
printf 'subjectAltName=DNS:localhost\nbasicConstraints=CA:FALSE\n' > "$tmp/srv.ext"
"$OPENSSL" x509 -req -in "$tmp/srv.csr" -CA "$tmp/ca.crt" -CAkey "$tmp/ca.key" \
    -CAcreateserial -days 1 -extfile "$tmp/srv.ext" -out "$tmp/srv.crt"

echo "== valid now =="
"$OPENSSL" verify -CAfile "$tmp/ca.crt" "$tmp/srv.crt" || true

echo
echo "== checked two years in the future: expired =="
future=$(python3 -c 'import time; print(int(time.time()) + 2*365*86400)')
"$OPENSSL" verify -attime "$future" -CAfile "$tmp/ca.crt" "$tmp/srv.crt" || true

echo
echo "== fields =="
"$OPENSSL" x509 -in "$tmp/srv.crt" -noout -dates
"$OPENSSL" x509 -in "$tmp/srv.crt" -noout -text | grep -A1 'Subject Alternative Name'

echo
echo "== a two-certificate bundle =="
cat "$tmp/ca.crt" "$tmp/srv.crt" > "$tmp/bundle.pem"
grep -c 'BEGIN CERTIFICATE' "$tmp/bundle.pem"
