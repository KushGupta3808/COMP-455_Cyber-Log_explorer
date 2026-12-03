#!/usr/bin/env bash
# Part B - Analysis and ranking (Kush Gupta)
# Reads the clean data that Part A produced (clean_logs.csv) and answers:
#   Step 3: which hosts are the most active?            (Top 3)
#   Step 4: which hosts have the most failed logins?    (Top 3)
#   Step 5: which users have the most failed logins?    (Top 3)
#   Step 6: which hours have the most failed logins?    (time windows, Top 5)
#
# Usage:
#   bash run_part_b.sh                  (uses outputs/clean_logs.csv)
#   bash run_part_b.sh outputs_edge     (another output folder from Part A)

OUT=${1:-outputs}

# Use "python" if it works (Windows / Git Bash), otherwise "python3" (Mac / Linux)
if python --version > /dev/null 2>&1; then PY=python; else PY=python3; fi

if [ ! -f "$OUT/clean_logs.csv" ]; then
    echo "No $OUT/clean_logs.csv found. Run Part A first: bash run_part_a.sh"
    exit 1
fi

echo "===== PART B: analysis and ranking ====="
echo

echo "Step 3: events per host (most active hosts), then the top 3"
cat "$OUT/clean_logs.csv" | $PY mapper_events_by_host.py | sort | $PY reducer_count.py \
    > "$OUT/events_by_host.txt"
cat "$OUT/events_by_host.txt"
echo "Top 3:"
$PY top_k.py 3 < "$OUT/events_by_host.txt" > "$OUT/top3_active_hosts.txt"
cat "$OUT/top3_active_hosts.txt"
echo

echo "Step 4: failed logins per host, then the top 3 hosts"
cat "$OUT/clean_logs.csv" | $PY mapper_failed_by_host.py | sort | $PY reducer_count.py \
    > "$OUT/failed_logins_by_host.txt"
cat "$OUT/failed_logins_by_host.txt"
echo "Top 3:"
$PY top_k.py 3 < "$OUT/failed_logins_by_host.txt" > "$OUT/top3_hosts.txt"
cat "$OUT/top3_hosts.txt"
echo

echo "Step 5: failed logins per user, then the top 3 users"
cat "$OUT/clean_logs.csv" | $PY mapper_failed_by_user.py | sort | $PY reducer_count.py \
    > "$OUT/failed_logins_by_user.txt"
cat "$OUT/failed_logins_by_user.txt"
echo "Top 3:"
$PY top_k.py 3 < "$OUT/failed_logins_by_user.txt" > "$OUT/top3_users.txt"
cat "$OUT/top3_users.txt"
echo

echo "Step 6: failed logins per one-hour window, then the 5 busiest hours"
cat "$OUT/clean_logs.csv" | $PY mapper_failed_by_hour.py | sort | $PY reducer_count.py \
    > "$OUT/failed_logins_by_hour.txt"
echo "Windows with at least one failed login: $(grep -c . "$OUT/failed_logins_by_hour.txt")"
echo "Top 5:"
$PY top_k.py 5 < "$OUT/failed_logins_by_hour.txt" > "$OUT/top5_hours.txt"
cat "$OUT/top5_hours.txt"
echo
echo "Part B done. All results are in the '$OUT' folder."
