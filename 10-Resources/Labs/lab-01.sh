#!/usr/bin/env bash
# Lab 1: find acronyms used in the books but missing from the glossary.
# Run from this directory: ./lab-01.sh
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
# a token of 2+ capitals, digits, or hyphens, ending in a letter/digit
acronym='\b[A-Z][A-Z0-9-]*[A-Z0-9]\b'

echo "== a sample of glossary entries (10-Resources/Resources.tex) =="
grep -oE '^[A-Z0-9][A-Za-z0-9#.-]* & ' "$root/10-Resources/Resources.tex" \
    | sed 's/ & //' | sort -u | head -20 | tr '\n' ' '; echo "..."

echo
echo "== most frequent ALL-CAPS tokens in the books =="
grep -rhoE "$acronym" "$root"/*/*.tex \
    | grep -vxE 'TEX|PDF|JSON|XML|HTML|HTTP|HTTPS|OK|D|H|P|N|K|M|G|B' \
    | sort | uniq -c | sort -rn | head -15 || true

echo
echo "== used but not in the glossary =="
glossary=$(grep -oE '^[A-Z0-9][A-Za-z0-9#.-]* & ' "$root/10-Resources/Resources.tex" | sed 's/ & //' | sort -u)
used=$(grep -rhoE "$acronym" "$root"/*/*.tex | sort -u)
comm -23 <(printf '%s\n' "$used") <(printf '%s\n' "$glossary") | head -15 || true
