#!/usr/bin/env bash
# Lab 1: Euclid's algorithm from the shell.
# Run from this directory: ./lab-01.sh
set -euo pipefail

# Override with e.g. OPENSSL=/usr/bin/openssl if your PATH has a broken build.
OPENSSL=${OPENSSL:-openssl}

echo "== gcd in pure bash arithmetic =="
a=1071
b=462
printf 'gcd(%d, %d)' "$a" "$b"
while (( b != 0 )); do
    r=$(( a % b ))
    a=$b
    b=$r
done
echo " = $a"

echo
echo "== primality with openssl =="
# openssl ships a primality test; try a few numbers.
for n in 97 100 1013 1071; do
    "$OPENSSL" prime "$n"
done

echo
echo "== modular arithmetic with bash arithmetic =="
# bash integers are 64-bit, so this is fine for small toys only.
p=17
for x in 3 5 7; do
    printf '%d * %d mod %d = %d\n' "$x" "$x" "$p" "$(( x * x % p ))"
done

echo
echo "== the same inverse check as the notebook =="
# a * a^-1 = 1 mod 12 for every unit a
for a in 1 5 7 11; do
    inv=$(python3 -c "print(pow($a, -1, 12))")
    printf '%2d * %2d = %3d = 1 mod 12\n' "$a" "$inv" "$(( a * inv ))"
done
