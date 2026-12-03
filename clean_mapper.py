#!/usr/bin/env python3
# Part A - Data preparation and core counting (Eesha)
# Step 1 - Cleaning mapper
# Reads raw CSV log lines, checks each one, and prints the good ones.
#
# Input : event_id,timestamp,host,user,event_type,source_ip,severity
# Output: the same 7 fields, cleaned, separated by commas
#
# Rules (Lecture 5):
#   - skip blank lines and the header line
#   - reject a record with the wrong number of fields
#   - reject a record whose timestamp, host or event_type is missing or invalid
#   - a missing user is replaced with "unknown" (a default with a clear meaning)
#   - remove extra spaces; make event_type lower case
# Rejected records go to stderr, never stdout, so they are not counted as data.

import csv
import sys
from datetime import datetime

VALID_EVENTS = ["login_failed", "login_success", "file_access",
                "malware_alert", "privilege_change"]

accepted = 0
rejected = 0

for row in csv.reader(sys.stdin):
    # Skip blank lines and the header line
    if "".join(row).strip() == "":
        continue
    if row[0].strip() == "event_id":
        continue

    # Check the number of fields
    if len(row) != 7:
        print(f"REJECTED (wrong number of fields): {row}", file=sys.stderr)
        rejected += 1
        continue

    # Remove extra spaces from every field
    event_id, timestamp, host, user, event_type, source_ip, severity = [f.strip() for f in row]
    event_type = event_type.lower()

    # Required fields must be present and valid
    if event_id == "":
        print(f"REJECTED (missing event_id): {row}", file=sys.stderr)
        rejected += 1
        continue

    try:
        datetime.fromisoformat(timestamp)
    except ValueError:
        print(f"REJECTED (invalid timestamp): {row}", file=sys.stderr)
        rejected += 1
        continue

    if host == "":
        print(f"REJECTED (missing host): {row}", file=sys.stderr)
        rejected += 1
        continue

    if event_type not in VALID_EVENTS:
        print(f"REJECTED (unknown event type): {row}", file=sys.stderr)
        rejected += 1
        continue

    # Optional field: fill in a missing user instead of rejecting the event
    if user == "":
        user = "unknown"

    accepted += 1
    print(",".join([event_id, timestamp, host, user, event_type, source_ip, severity]))

# Record how many rows were accepted or rejected (Lecture 5, step 6)
print(f"SUMMARY: accepted {accepted}, rejected {rejected}", file=sys.stderr)
