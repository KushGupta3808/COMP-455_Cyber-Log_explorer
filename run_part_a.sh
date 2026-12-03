#!/usr/bin/env bash
# Part A - Data preparation and core counting (Eesha)
#   Step 1: clean the raw data and remove duplicates  -> clean_logs.csv
#   Step 2: count events of each type                 -> events_by_type.txt
# Each step is the Lab 4 pipeline:  cat input | python mapper.py | sort | python reducer.py
#
# Usage:
#   bash run_part_a.sh                                   (uses data/security_logs.csv)
#   bash run_part_a.sh data/edge_cases.csv outputs_edge  (any input file and output folder)

INPUT=${1:-data/security_logs.csv}
OUT=${2:-outputs}

# Use "python" if it works (Windows / Git Bash), otherwise "python3" (Mac / Linux)
if python --version > /dev/null 2>&1; then PY=python; else PY=python3; fi

mkdir -p "$OUT"
echo "===== PART A: data preparation and core counting ====="
echo "Input file: $INPUT"
echo

echo "Step 1: clean the data and remove duplicates"
cat "$INPUT" | $PY clean_mapper.py 2> "$OUT/rejected_records.txt" \
    | sort | $PY dedupe_reducer.py 2> "$OUT/duplicates.txt" > "$OUT/clean_logs.csv"
cat "$OUT/rejected_records.txt" "$OUT/duplicates.txt"
echo "Clean records: $(grep -c . "$OUT/clean_logs.csv")"
echo

echo "Step 2: events of each type"
cat "$OUT/clean_logs.csv" | $PY mapper_event_type.py | sort | $PY reducer_count.py \
    > "$OUT/events_by_type.txt"
cat "$OUT/events_by_type.txt"
echo
echo "Part A done. Clean data saved as $OUT/clean_logs.csv"
