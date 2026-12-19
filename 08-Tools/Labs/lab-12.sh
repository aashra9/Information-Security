#!/usr/bin/env bash
# Lab 12: Trivy walkthrough.
# Run from this directory: ./lab-12.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/requirements.txt" <<'EOF'
requests==2.19.0
flask==0.5
urllib3==2.2.1
EOF
echo "== a lockfile to scan =="
cat "$tmp/requirements.txt"

echo
echo "== a miniature scanner =="
python3 - "$tmp/requirements.txt" <<'EOF'
import sys
ADVISORIES = {
    "requests": {"bad": "2.19.0", "fixed": "2.20.0", "severity": "HIGH"},
    "flask":    {"bad": "0.5",    "fixed": None,     "severity": "MEDIUM"},
}
for line in open(sys.argv[1]):
    if "==" not in line:
        continue
    name, version = line.strip().split("==")
    adv = ADVISORIES.get(name)
    if adv and version == adv["bad"]:
        fix = adv["fixed"] or "no fix available"
        print(f"{name} {version}: {adv['severity']} ({fix})")
EOF

echo
if command -v trivy >/dev/null; then
    echo "== trivy fs on this repository's lockfile (may download its DB) =="
    trivy fs --scanners vuln --quiet "$tmp/requirements.txt" || true
else
    echo "(trivy not installed: skipping the real scan)"
    echo "  install: brew install trivy   /   apt install trivy"
fi
