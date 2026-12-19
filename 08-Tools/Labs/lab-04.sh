#!/usr/bin/env bash
# Lab 04: CFSSL walkthrough.
# Run from this directory: ./lab-04.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== a CFSSL-style config (JSON) =="
cat > "$tmp/ca-config.json" <<'EOF'
{
  "signing": {
    "default": { "expiry": "8760h" },
    "profiles": {
      "server": {
        "usages": ["signing", "key encipherment", "server auth"],
        "expiry": "720h"
      }
    }
  }
}
EOF
cat "$tmp/ca-config.json"

echo
echo "== profiles as seen by a script =="
python3 - "$tmp/ca-config.json" <<'EOF'
import json, sys
cfg = json.load(open(sys.argv[1]))["signing"]
for name, prof in cfg["profiles"].items():
    print(f"{name}: usages={prof['usages']} expiry={prof['expiry']}")
EOF

echo
if command -v cfssl >/dev/null && command -v cfssljson >/dev/null; then
    echo "== cfssl: create a CA and a server certificate =="
    cd "$tmp"
    cfssl print-defaults csr > ca-csr.json
    cfssl gencert -initca ca-csr.json | cfssljson -bare ca
    cfssl print-defaults csr > server-csr.json
    python3 - <<'EOF'
import json
csr = json.load(open("server-csr.json"))
csr["hosts"] = ["localhost", "127.0.0.1"]
csr["CN"] = "localhost"
json.dump(csr, open("server-csr.json", "w"))
EOF
    cfssl gencert -ca ca.pem -ca-key ca-key.pem -config ca-config.json \
        -profile server server-csr.json | cfssljson -bare server
    cfssl certinfo -cert server.pem | head -12
else
    echo "(cfssl/cfssljson not installed: skipping the CLI part)"
fi
