#!/usr/bin/env python3
# Part B - Analysis and ranking (Kush Gupta)
# Step 3 - Mapper: which hosts are the most active?
# Counts every event on each host, whatever its type.
# Input : cleaned records
# Output: host <TAB> 1

import sys

for line in sys.stdin:
    fields = line.strip().split(",")
    if len(fields) != 7:
        continue

    host = fields[2]
    print(f"{host}\t1")
