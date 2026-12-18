#!/usr/bin/env bash
# Lab 1: looking at the network stack from the shell.
# Run from this directory: ./lab-01.sh
set -euo pipefail

echo "== loopback interface =="
ifconfig lo0 | head -4

echo
echo "== routing table (first entries) =="
netstat -rn | head -6

echo
echo "== ping the loopback =="
ping -c 2 127.0.0.1

echo
echo "== ARP cache =="
arp -an | head -5
