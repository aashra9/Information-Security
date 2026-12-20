#!/usr/bin/env bash
# Lab 2: a quick, read-only risk checklist for this machine.
# Run from this directory: ./lab-02.sh
set -euo pipefail

echo "== SSH key permissions (should be 600 for private keys) =="
ls -la ~/.ssh 2>/dev/null | grep -E 'id_|\.pem' | head -5 || echo "(no ~/.ssh)"

echo
echo "== disk encryption (macOS) =="
fdesetup status 2>/dev/null || echo "(fdesetup unavailable)"

echo
echo "== Gatekeeper / SIP =="
spctl --status 2>/dev/null || true
csrutil status 2>/dev/null || true

echo
echo "== world-writable directories in /tmp =="
find /tmp -maxdepth 1 -type d -perm -o+w 2>/dev/null | head -5

echo
echo "== map findings to risks (likelihood x impact, 1-5) =="
python3 - <<'EOF'
risks = [
    ("weak SSH key permissions", 3, 5),
    ("full disk unencrypted",     2, 5),
    ("world-writable /tmp dirs",  3, 2),
]
for name, likelihood, impact in sorted(risks, key=lambda r: -r[1]*r[2]):
    print(f"{likelihood*impact:2d}  {name}  (L{likelihood} x I{impact})")
EOF
