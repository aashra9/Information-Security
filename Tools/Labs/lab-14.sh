#!/usr/bin/env bash
# Lab 14: Z3 walkthrough.
# Run from this directory: ./lab-14.sh
set -euo pipefail

echo "== is z3 available to python? =="
if python3 -c 'import z3' 2>/dev/null; then
    python3 - <<'EOF'
from z3 import Ints, Solver, sat, BitVec, BitVecVal, ULT

x, y = Ints("x y")
s = Solver()
s.add(x > 0, y > 0, x * x + y * y == 25)
print("x^2 + y^2 = 25 ->", s.check(), s.model() if s.check() == sat else "")

# proving by unsat: negate the claim
s = Solver()
s.add(x + y != y + x)
print("x + y = y + x for all ints ->", s.check(), "(unsat means the claim holds)")

# bit-vectors: overflow with 8-bit unsigned arithmetic
b = BitVec("b", 8)
s = Solver()
s.add(ULT(b + BitVecVal(1, 8), b))
print("b + 1 < b (8-bit) ->", s.check(), s.model() if s.check() == sat else "")
EOF
else
    echo "(z3-solver not installed: pip install -r ../../requirements-labs.txt)"
    echo "  a small puzzle instead:"
    python3 - <<'EOF'
# brute force the same overflow question with 8-bit wraparound
for b in range(256):
    if (b + 1) % 256 < b:
        print(f"b = {b}: b + 1 wraps to {(b + 1) % 256} < {b}")
EOF
fi
