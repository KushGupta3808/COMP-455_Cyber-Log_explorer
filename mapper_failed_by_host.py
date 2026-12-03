#!/usr/bin/env python3
# Part B - Analysis and ranking (Kush Gupta)
# Step 4 - Mapper: how many failed logins on each host?
# Input : cleaned records
# Output: host <TAB> 1, only for failed logins (other events print nothing)

import sys

for line in sys.stdin:
    fields = line.strip().split(",")
    if len(fields) != 7:
        continue

    host = fields[2]
    event_type = fields[4]
    if event_type == "login_failed":
        print(f"{host}\t1")
