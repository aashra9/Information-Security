#!/usr/bin/env bash
# Lab 02: Terraform walkthrough (runs the parts that are possible locally).
# Run from this directory: ./lab-02.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/main.tf" <<'EOF'
resource "random_password" "db" {
  length  = 24
  special = true
}
EOF

echo "== sample state (what Terraform remembers) =="
cat > "$tmp/terraform.tfstate" <<'EOF'
{
  "version": 4,
  "resources": [
    {
      "type": "random_password",
      "name": "db",
      "instances": [
        { "attributes": { "id": "abc123", "length": 24, "result": "s3cret" } }
      ]
    }
  ]
}
EOF
cat "$tmp/terraform.tfstate"

echo
echo "== resources recorded in the state =="
python3 - "$tmp/terraform.tfstate" <<'EOF'
import json, sys
state = json.load(open(sys.argv[1]))
for r in state["resources"]:
    print(f'{r["type"]}.{r["name"]}', r["instances"][0]["attributes"])
EOF

echo
if command -v terraform >/dev/null; then
    echo "== terraform fmt =="
    cp "$tmp/main.tf" "$tmp/fmt.tf"
    terraform fmt -check -diff "$tmp/fmt.tf" || true
else
    echo "(terraform not installed: skipping the CLI part)"
    echo "  install from https://developer.hashicorp.com/terraform to run it"
fi
