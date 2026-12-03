#!/usr/bin/env bash
# Main program: runs the whole project on your own computer - no Hadoop needed.
#   Part A (Eesha):      run_part_a.sh  - clean the data, count event types
#   Part B (Kush Gupta): run_part_b.sh  - most active hosts, failed logins by
#                                         host, user and hour, Top-K
# Every step is the Lab 4 pipeline:  cat input | python mapper.py | sort | python reducer.py
# "sort" plays the role of Hadoop's shuffle and sort.
#
# Usage:
#   bash run_all.sh                                   (uses data/security_logs.csv)
#   bash run_all.sh data/edge_cases.csv outputs_edge  (any input file and output folder)

INPUT=${1:-data/security_logs.csv}
OUT=${2:-outputs}

bash run_part_a.sh "$INPUT" "$OUT" || exit 1
echo
bash run_part_b.sh "$OUT"
