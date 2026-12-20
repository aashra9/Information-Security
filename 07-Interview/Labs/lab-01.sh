#!/usr/bin/env bash
# Lab 1: assemble a brief from a template with sed.
# Run from this directory: ./lab-01.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/brief.md" <<'EOF'
# Incident brief --- {{DATE}}

**Bottom line:** {{BLUF}}

**Impact:** {{IMPACT}}

**Decision requested:** {{ASK}}
EOF

date_str=$(date -u +%Y-%m-%d)
bluf="Login failed for ~12% of customers for 3h20m because a TLS certificate expired unnoticed."
impact="~18k failed sessions; no data exposure; support load +40% for the day."
ask="Approve the 2-day budget to automate certificate renewal and expiry alerting."

sed -e "s|{{DATE}}|$date_str|" \
    -e "s|{{BLUF}}|$bluf|" \
    -e "s|{{IMPACT}}|$impact|" \
    -e "s|{{ASK}}|$ask|" \
    "$tmp/brief.md"
