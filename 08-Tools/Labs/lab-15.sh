#!/usr/bin/env bash
# Lab 15: Lean 4 walkthrough.
# Run from this directory: ./lab-15.sh
set -euo pipefail

if ! command -v lean >/dev/null; then
    echo "(lean not installed: see https://lean-lang.org/install or elan)"
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== toolchain =="
lean --version

echo
echo "== a small proof file =="
cat > "$tmp/Basic.lean" <<'EOF'
theorem add_comm_example (a b : Nat) : a + b = b + a := Nat.add_comm a b

theorem two_times (n : Nat) : 2 * n = n + n := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [Nat.mul_succ, ih]
      omega

theorem wrong (n : Nat) : n + 1 = n := by
  rfl
EOF
cat "$tmp/Basic.lean"

echo
echo "== checking the file (the last theorem is false on purpose) =="
lean "$tmp/Basic.lean" || true
