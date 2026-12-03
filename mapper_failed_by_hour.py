#!/usr/bin/env python3
# Part B - Analysis and ranking (Kush Gupta)
# Step 6 - Mapper: how many failed logins in each one-hour time window?
# Uses a tumbling window (Lecture 7): fixed, non-overlapping one-hour periods.
# An event at 09:41 belongs to the 09:00-10:00 window.
#
# Input : cleaned records
# Output: window_start <TAB> 1, only for failed logins
#         e.g.  2026-10-01 09:00 <TAB> 1

import sys

for line in sys.stdin:
    fields = line.strip().split(",")
    if len(fields) != 7:
        continue

    timestamp = fields[1]          # e.g. 2026-10-01T09:41:00
    event_type = fields[4]
    if event_type == "login_failed":
        date = timestamp[0:10]     # 2026-10-01
        hour = timestamp[11:13]    # 09
        window = f"{date} {hour}:00"
        print(f"{window}\t1")
