#!/usr/bin/env bash
# Lab 03: HashiCorp Vault walkthrough.
# Run from this directory: ./lab-03.sh
set -euo pipefail

if ! command -v vault >/dev/null; then
    echo "(vault not installed: showing what the commands would be)"
    cat <<'EOF'
  vault server -dev &
  export VAULT_ADDR='http://127.0.0.1:8200'
  export VAULT_TOKEN='<root token printed by the server>'
  vault kv put secret/db username=app password=s3cret
  vault kv get secret/db
  vault kv get -field=password secret/db
EOF
    exit 0
fi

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

echo "== starting a development server =="
vault server -dev -dev-root-token-id=root > "$tmp/vault.log" 2>&1 &
server_pid=$!
export VAULT_ADDR='http://127.0.0.1:8200'
export VAULT_TOKEN=root

for _ in $(seq 1 20); do
    vault status >/dev/null 2>&1 && break
    sleep 0.5
done
vault status | head -6 || true

echo
echo "== KV secrets =="
vault kv put secret/db username=app password=s3cret
vault kv get secret/db
vault kv get -field=password secret/db
