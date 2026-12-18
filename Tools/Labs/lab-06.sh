#!/usr/bin/env bash
# Lab 06: Wireshark / tshark walkthrough.
# Run from this directory: ./lab-06.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "== build a two-packet pcap with python =="
python3 - "$tmp/lab.pcap" <<'EOF'
import socket, struct, sys

def packet(payload, sport=5353, dport=53):
    udp = struct.pack("!HHHH", sport, dport, 8 + len(payload), 0)
    total = 20 + len(udp) + len(payload)
    ip = struct.pack("!BBHHHBBH4s4s", 0x45, 0, total, 1, 0, 64, 17, 0,
                     socket.inet_aton("192.0.2.1"), socket.inet_aton("192.0.2.2"))
    eth = bytes(6) + bytes(6) + struct.pack("!H", 0x0800)
    return eth + ip + udp + payload

frames = [packet(b"first"), packet(b"second", dport=443)]
out = struct.pack("<IHHiIII", 0xA1B2C3D4, 2, 4, 0, 0, 65535, 1)
for i, f in enumerate(frames):
    out += struct.pack("<IIII", 0, i, len(f), len(f)) + f
open(sys.argv[1], "wb").write(out)
print("wrote", sys.argv[1])
EOF

if command -v tshark >/dev/null; then
    echo
    echo "== tshark reads the capture =="
    tshark -r "$tmp/lab.pcap"
    echo
    echo "== display filter: only DNS-port packets =="
    tshark -r "$tmp/lab.pcap" -Y 'udp.port == 53'
else
    echo "(tshark not installed: install wireshark or wireshark-cli to read the capture)"
fi
