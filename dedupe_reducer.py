#!/usr/bin/env python3
# Part A - Data preparation and core counting (Eesha)
# Step 1 - Duplicate-removal reducer
# Reads the cleaned records AFTER sort and prints each record only once.
#
# The whole cleaned line is the key. Sorting puts identical lines next to
# each other, so a duplicate is simply a line that matches the line before it.

import sys

previous = None
duplicates = 0

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue

    if line == previous:
        duplicates += 1      # same record as the one before: skip it
        continue

    print(line)
    previous = line

print(f"SUMMARY: duplicates removed {duplicates}", file=sys.stderr)
