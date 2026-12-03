#!/usr/bin/env python3
"""Compute a FirstFind commitment OFFLINE: sha256(salt + ":" + report).

Usage: python3 scripts/commit.py report.md
Prints a fresh random salt and the commitment. Keep the salt and the exact
report file: you need both to Reveal later. Nothing is sent anywhere.
"""
import hashlib
import secrets
import sys

text = open(sys.argv[1], encoding="utf-8").read() if len(sys.argv) > 1 else sys.stdin.read()
salt = sys.argv[2] if len(sys.argv) > 2 else secrets.token_hex(16)
if len(salt) < 16:
    sys.exit("salt must be at least 16 bytes")
print("salt:      ", salt)
print("commitment:", hashlib.sha256((salt + ":" + text).encode("utf-8")).hexdigest())
