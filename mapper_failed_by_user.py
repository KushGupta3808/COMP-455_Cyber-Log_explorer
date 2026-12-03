#!/usr/bin/env python3
# Part B - Analysis and ranking (Kush Gupta)
# Step 5 - Mapper: which user accounts have the most failed logins?
# Input : cleaned records
# Output: user <TAB> 1, only for failed logins (other events print nothing)

import sys

for line in sys.stdin:
    fields = line.strip().split(",")
    if len(fields) != 7:
        continue

    user = fields[3]
    event_type = fields[4]
    if event_type == "login_failed":
        print(f"{user}\t1")
