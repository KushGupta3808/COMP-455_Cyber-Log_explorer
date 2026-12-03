#!/usr/bin/env python3
# Part A - Data preparation and core counting (Eesha)
# Step 2 - Mapper: how many events of each type?
# Input : cleaned records
# Output: event_type <TAB> 1

import sys

for line in sys.stdin:
    fields = line.strip().split(",")
    if len(fields) != 7:
        continue

    event_type = fields[4]
    print(f"{event_type}\t1")
