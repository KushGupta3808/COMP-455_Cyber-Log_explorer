#!/usr/bin/env python3
# Part A - Data preparation and core counting (Eesha)
# Reducer used by Steps 2 to 6 (the same idea as the Lab 4 reducer).
# Reads sorted "key <TAB> count" lines and prints the total for each key.
#
# Because the input is sorted, all lines with the same key arrive together.
# We keep a running total and print it when the key changes.
#
# This reducer can also be used as a COMBINER on Hadoop: adding partial
# totals gives the same final answer.

import sys

current_key = None
current_total = 0

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue

    key, value = line.split("\t")
    value = int(value)

    if key == current_key:
        current_total += value
    else:
        if current_key is not None:
            print(f"{current_key}\t{current_total}")
        current_key = key
        current_total = value

# Print the last group (the loop ends without printing it)
if current_key is not None:
    print(f"{current_key}\t{current_total}")
