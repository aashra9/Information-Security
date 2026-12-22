#!/usr/bin/env bash
# Combine every book PDF, in directory order 00-General ... 10-Resources,
# into a single Information-Security.pdf at the repository root.
# Usage: scripts/combine-all.sh [--with-labs]
set -eo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "$0")/.." && pwd)
OUT="$ROOT_DIR/Information-Security.pdf"
WITH_LABS=false

for arg in "$@"; do
    case "$arg" in
        --with-labs) WITH_LABS=true ;;
        -h|--help)
            echo "Usage: $0 [--with-labs]"
            echo "  Combines the book PDFs (00-General ... 10-Resources) into Information-Security.pdf."
            echo "  --with-labs  also append each book's Labs/*.pdf right after it."
            exit 0 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

pdfs=()
missing=""

for dir in "$ROOT_DIR"/[0-9][0-9]-*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    main=$(find "$dir" -maxdepth 1 -name '*.pdf' | sort | head -1)
    if [ -z "$main" ]; then
        missing="$missing $name"
        continue
    fi
    pdfs+=("$main")
    if $WITH_LABS; then
        while IFS= read -r lab; do
            pdfs+=("$lab")
        done < <(find "${dir%/}/Labs" -maxdepth 1 -name '*.pdf' 2>/dev/null | sort)
    fi
done

if [ -n "$missing" ]; then
    echo "Missing PDFs for:$missing" >&2
    echo "Run 'make pdf' (and 'make labs' for --with-labs) first." >&2
    exit 1
fi

if [ "${#pdfs[@]}" -eq 0 ]; then
    echo "No PDFs found under $ROOT_DIR." >&2
    exit 1
fi

printf 'Combining %d PDFs:\n' "${#pdfs[@]}"
printf '  %s\n' "${pdfs[@]#"$ROOT_DIR"/}"

if command -v python3 >/dev/null 2>&1 && python3 -c 'import pypdf' 2>/dev/null; then
    # Preferred: keeps bookmarks and internal links (see combine-pdfs.py).
    python3 "$ROOT_DIR/scripts/combine-pdfs.py" "$OUT" "${pdfs[@]}"
elif command -v pdfunite >/dev/null 2>&1; then
    echo "pypdf not found: falling back to pdfunite (internal links will not resolve)." >&2
    pdfunite "${pdfs[@]}" "$OUT"
elif command -v gs >/dev/null 2>&1; then
    echo "pypdf and pdfunite not found: falling back to gs (no links or bookmarks)." >&2
    gs -q -dNOPAUSE -dBATCH -sDEVICE=pdfwrite -sOutputFile="$OUT" "${pdfs[@]}"
else
    echo "None of pypdf, pdfunite (poppler), or gs is available." >&2
    exit 1
fi

echo "Wrote $OUT"
