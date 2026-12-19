#!/usr/bin/env bash
# Lab 13: Semgrep walkthrough.
# Run from this directory: ./lab-13.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/sample.py" <<'EOF'
import os
import subprocess

subprocess.run("ls", shell=True)        # flagged
subprocess.run(["ls", "-l"])            # safe
os.system("whoami")                    # flagged
cfg = {"shell": True}                  # not a call: not flagged
EOF

cat > "$tmp/rules.yaml" <<'EOF'
rules:
  - id: insecure-subprocess-shell
    patterns:
      - pattern: subprocess.$FUNC(..., shell=True, ...)
    message: shell=True can lead to command injection
    severity: WARNING
    languages: [python]
EOF

echo "== the sample =="
cat "$tmp/sample.py"

echo
if command -v semgrep >/dev/null; then
    echo "== semgrep =="
    semgrep --quiet --config "$tmp/rules.yaml" "$tmp/sample.py" || true
else
    echo "(semgrep not installed: skipping; pip install semgrep to run it)"
fi

echo
echo "== for comparison, plain grep =="
grep -n 'shell=True' "$tmp/sample.py" || true
