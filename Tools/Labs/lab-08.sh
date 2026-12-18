#!/usr/bin/env bash
# Lab 08: Kubernetes walkthrough.
# Run from this directory: ./lab-08.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
        - name: web
          image: nginx:1.27
          ports:
            - containerPort: 80
EOF

echo "== the manifest =="
cat "$tmp/deployment.yaml"

echo
echo "== images referenced =="
python3 - "$tmp/deployment.yaml" <<'EOF'
import sys, yaml
doc = yaml.safe_load(open(sys.argv[1]))
for c in doc["spec"]["template"]["spec"]["containers"]:
    print(c["name"], "->", c["image"])
EOF

echo
if command -v kubectl >/dev/null; then
    echo "== client-side dry run (no cluster needed) =="
    kubectl apply --dry-run=client --validate=false -f "$tmp/deployment.yaml" || true
    echo
    echo "== kubectl talks to which cluster? =="
    kubectl config current-context 2>/dev/null || echo "(no kubeconfig context set)"
else
    echo "(kubectl not installed: skipping the CLI part)"
fi
