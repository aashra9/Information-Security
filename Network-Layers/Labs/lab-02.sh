#!/usr/bin/env bash
# Lab 2: raw sockets on loopback with nc.
# Run from this directory: ./lab-02.sh
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

port=$(( 20000 + RANDOM % 20000 ))

echo "== UDP: one datagram =="
# -w bounds the listener: a UDP server never sees an EOF, so it exits by timeout.
nc -u -l "$port" -w2 > "$tmp/udp.txt" &
listener=$!
sleep 0.3
echo "hello over UDP" | nc -u -w1 127.0.0.1 "$port" || true
wait "$listener" || true
cat "$tmp/udp.txt"

echo
echo "== TCP: one connection =="
port=$(( port + 1 ))
nc -l "$port" > "$tmp/tcp.txt" &
listener=$!
sleep 0.3
# -w1 makes the client close after the write, so the server sees EOF and exits.
echo "hello over TCP" | nc -w1 127.0.0.1 "$port" || true
wait "$listener" || true
cat "$tmp/tcp.txt"

echo
echo "== who is listening right now? =="
lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | head -5 || echo "(lsof unavailable)"
