#!/usr/bin/env bash
# Lab 1: Shamir secret sharing with bash arithmetic (p = 101).
# Run from this directory: ./lab-01.sh
set -euo pipefail

p=101
secret=42
slope=17

f() { local x=$1; echo $(( (secret + slope * x) % p )); }

x1=1; y1=$(f $x1)
x2=2; y2=$(f $x2)
x3=3; y3=$(f $x3)
echo "shares: ($x1, $y1)  ($x2, $y2)  ($x3, $y3)"

inv() {
    local a=$(( ($1 % p + p) % p ))
    for i in $(seq 1 $((p - 1))); do
        if [ $(( a * i % p )) -eq 1 ]; then echo "$i"; return; fi
    done
}

reconstruct() {  # reconstruct <xa> <ya> <xb> <yb>
    local xa=$1 ya=$2 xb=$3 yb=$4
    local la=$(( ((0 - xb) % p + p) % p ))
    local lb=$(( ((0 - xa) % p + p) % p ))
    la=$(( la * $(inv $(( xa - xb ))) % p ))
    lb=$(( lb * $(inv $(( xb - xa ))) % p ))
    echo $(( (ya * la + yb * lb) % p ))
}

echo "reconstruct from shares 1,2: $(reconstruct $x1 $y1 $x2 $y2)"
echo "reconstruct from shares 2,3: $(reconstruct $x2 $y2 $x3 $y3)"
echo "(both must equal the secret $secret)"
