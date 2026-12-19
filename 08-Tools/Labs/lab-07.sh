#!/usr/bin/env bash
# Lab 07: Docker walkthrough.
# Run from this directory: ./lab-07.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/Dockerfile" <<'EOF'
FROM python:3.12-slim
WORKDIR /app
COPY app.py .
USER 1000
CMD ["python", "app.py"]
EOF
cat > "$tmp/app.py" <<'EOF'
print("hello from inside the container")
EOF

echo "== the Dockerfile =="
cat "$tmp/Dockerfile"

if command -v docker >/dev/null && docker info >/dev/null 2>&1; then
    echo
    echo "== build and run =="
    docker build -q -t lab07 "$tmp"
    docker run --rm lab07
else
    echo
    echo "(docker daemon not available: skipping build and run)"
fi
