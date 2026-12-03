#!/usr/bin/env python3
# Part B - Analysis and ranking (Kush Gupta)
# Top-K (Lecture 6), stage 2.
# Reads the reducer's totals ("key <TAB> total") and prints the K largest.
#
# Stage 1 (the counting job) must finish first, so every total is a full
# global total. A partial count from one mapper is not a global count.
#
# Ties: equal totals are ordered alphabetically by key, so the result is
# the same on every run.
#
# Usage: python top_k.py 3 < totals.txt     (K defaults to 3)

import sys

k = 3
if len(sys.argv) > 1:
    k = int(sys.argv[1])

totals = []
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    key, total = line.split("\t")
    totals.append((key, int(total)))

# Highest total first; for equal totals, alphabetical order of the key
totals.sort(key=lambda item: (-item[1], item[0]))

rank = 1
for key, total in totals[:k]:
    print(f"{rank}\t{key}\t{total}")
    rank += 1
