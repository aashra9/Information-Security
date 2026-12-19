#!/usr/bin/env bash
# Deterministic LaTeX build for a single book.
# Usage: scripts/build-latex.sh path/to/Book[.tex]
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 path/to/Book.tex" >&2
  exit 2
fi

TEX_FILE=$1
# LaTeX Workshop's %DOC% placeholder omits the extension; accept both forms.
if [ ! -f "$TEX_FILE" ] && [ -f "$TEX_FILE.tex" ]; then
  TEX_FILE="$TEX_FILE.tex"
fi
if [ ! -f "$TEX_FILE" ]; then
  echo "LaTeX source not found: $TEX_FILE" >&2
  exit 2
fi

DOC_DIR=$(cd -- "$(dirname -- "$TEX_FILE")" && pwd)
BASE=$(basename -- "$TEX_FILE" .tex)
ROOT_DIR=$(cd -- "$(dirname -- "$0")/.." && pwd)
cd -- "$DOC_DIR"

# Let LaTeX/BibTeX find shared resources by name instead of fragile ../ paths.
export TEXINPUTS="$ROOT_DIR/Files/Style:${TEXINPUTS:-}"
export BIBINPUTS="$ROOT_DIR/Bibliography:${BIBINPUTS:-}"
export BSTINPUTS="$ROOT_DIR/Bibliography:${BSTINPUTS:-}"

# Start from a clean auxiliary state so stale .aux/.bbl files cannot hide errors.
rm -f -- \
  "$BASE.aux" "$BASE.bbl" "$BASE.blg" "$BASE.bcf" "$BASE.idx" \
  "$BASE.ilg" "$BASE.ind" "$BASE.log" "$BASE.out" "$BASE.toc" \
  "$BASE.fls" "$BASE.fdb_latexmk" "$BASE.run.xml" "$BASE.synctex.gz" \
  "$BASE-blx.bib" "$BASE.pass1.log" "$BASE.pass2.log" "$BASE.pass3.log" \
  "$BASE.bibtex.log" "$BASE.makeindex.log"

run_pdflatex() {
  local pass=$1
  local draft=""
  # Only the final pass needs to write the PDF; earlier passes still
  # produce .aux/.toc/.idx, which is all bibtex, makeindex, and the
  # cross-reference resolution need.
  if [ "$pass" -lt 3 ]; then
    draft="-draftmode"
  fi
  echo "==> $BASE.tex: pdflatex pass $pass"
  pdflatex \
    $draft \
    -shell-escape \
    -synctex=1 \
    -interaction=nonstopmode \
    -halt-on-error \
    -file-line-error \
    -recorder \
    "$BASE.tex" > "$BASE.pass$pass.log" 2>&1 || {
      echo "pdflatex pass $pass failed; see $DOC_DIR/$BASE.pass$pass.log" >&2
      tail -n 40 "$BASE.pass$pass.log" >&2
      exit 1
    }
  if grep -q '^!' "$BASE.pass$pass.log"; then
    echo "pdflatex pass $pass reported errors; see $DOC_DIR/$BASE.pass$pass.log" >&2
    grep -n '^!' "$BASE.pass$pass.log" | head -n 20 >&2
    exit 1
  fi
}

# Pass 1 creates the .aux/.bcf/.idx files.
run_pdflatex 1

# All books use plain BibTeX with the shared references.bib.
if grep -q '\\bibdata{' "$BASE.aux" 2>/dev/null; then
  echo "==> $BASE.aux: bibtex"
  bibtex "$BASE" > "$BASE.bibtex.log" 2>&1 || {
    echo "bibtex failed; see $DOC_DIR/$BASE.bibtex.log" >&2
    tail -n 40 "$BASE.bibtex.log" >&2
    exit 1
  }
fi

if [ -f "$BASE.idx" ]; then
  echo "==> $BASE.idx: makeindex"
  makeindex "$BASE.idx" > "$BASE.makeindex.log" 2>&1 || {
    echo "makeindex failed; see $DOC_DIR/$BASE.makeindex.log" >&2
    tail -n 40 "$BASE.makeindex.log" >&2
    exit 1
  }
fi

# Resolve citations, index entries, and cross references.
run_pdflatex 2
run_pdflatex 3

if grep -Eq 'There were undefined (references|citations)|undefined on input line' "$BASE.pass3.log"; then
  echo "Unresolved references or citations in $DOC_DIR/$BASE.tex" >&2
  grep -E 'undefined|There were undefined' "$BASE.pass3.log" | head -n 30 >&2
  exit 1
fi

echo "==> built $DOC_DIR/$BASE.pdf"
