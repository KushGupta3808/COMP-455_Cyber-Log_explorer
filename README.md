# Cybersecurity Log Explorer

COMP 455 group project. Members: Kush Gupta, Eesha.

We analyse a week of security events to answer five questions:

1. How many events of each type happened?
2. Which hosts are the most active? (Top 3)
3. Which hosts had the most failed logins? (Top 3)
4. Which user accounts had the most failed logins? (Top 3)
5. In which one-hour periods were failed logins highest?

Failed logins can mean someone is trying to guess a password. Knowing which computers, accounts and times are worst tells a security team where to look first.

## The data

- **File:** `data/security_logs.csv`, the instructor-provided file `01_cybersecurity_logs.csv` from the course `Data.zip`.
- **One row** is one security event on one computer.
- **Fields:** `event_id, timestamp, host, user, event_type, source_ip, severity`
- **Example row:** `1,2026-10-01T06:13:00,host-E,eve,login_failed,10.0.5.25,medium`
- **Size:** 721 rows. 6 hosts (host-A to host-F), 5 users, 5 event types, 1 to 7 October 2026.

**Problems found in the data:**

- Event 29 appears twice. The second copy is the last line of the file.
- Event 11 has no user.
- Lines end with Windows line endings (`\r\n`). `strip()` and the `csv` module handle this.

## Who built what

The project is split into two parts. Each part can be run on its own, and each file starts with a comment naming its part and owner.

| | Part A: data preparation and core counting | Part B: analysis and ranking |
| --- | --- | --- |
| **Owner** | Eesha | Kush Gupta |
| **Steps** | 1. Clean and remove duplicates; 2. Events of each type | 3. Most active hosts; 4. Failed logins per host; 5. Failed logins per user; 6. Failed logins per hour |
| **Code** | `clean_mapper.py`, `dedupe_reducer.py`, `mapper_event_type.py`, `reducer_count.py`, `run_part_a.sh`, `run_hadoop.sh` | `mapper_events_by_host.py`, `mapper_failed_by_host.py`, `mapper_failed_by_user.py`, `mapper_failed_by_hour.py`, `top_k.py`, `run_part_b.sh`, `run_all.sh` |
| **Test data** | `data/edge_cases.csv`, `data/empty.csv` | checks that totals agree across steps |
| **Course techniques** | Data cleaning and parsing (Lecture 5), mapping and grouping (Lectures 2 and 4), combiner (Lecture 5) | Filtering in the mapper, Top-K (Lecture 6), time windows (Lecture 7) |
| **Output** | `clean_logs.csv`, `events_by_type.txt` | `top3_active_hosts.txt`, `top3_hosts.txt`, `top3_users.txt`, `top5_hours.txt` and their totals |

**How the parts connect:** Part A produces `outputs/clean_logs.csv`, and every step in Part B reads that file. Part B also uses Part A's reducer, `reducer_count.py`.

Both members worked on the data inspection, the README and the report, and both understand the whole pipeline.

## The files

| File | Part | What it does |
| --- | --- | --- |
| `clean_mapper.py` | A | Step 1 mapper: reads the raw CSV, rejects bad records (shown on screen), fills a missing user with `unknown`, removes extra spaces |
| `dedupe_reducer.py` | A | Step 1 reducer: after sorting, identical records sit together, so it prints each record once |
| `mapper_event_type.py` | A | Step 2 mapper: prints `event_type<TAB>1` |
| `reducer_count.py` | A | Reducer for Steps 2 to 6, the same as the Lab 4 reducer: adds up the 1s for each key |
| `mapper_events_by_host.py` | B | Step 3 mapper: prints `host<TAB>1` for every event |
| `mapper_failed_by_host.py` | B | Step 4 mapper: prints `host<TAB>1` for failed logins only |
| `mapper_failed_by_user.py` | B | Step 5 mapper: prints `user<TAB>1` for failed logins only |
| `mapper_failed_by_hour.py` | B | Step 6 mapper: prints `window<TAB>1` for failed logins, where the window is the hour, e.g. `2026-10-01 09:00` |
| `top_k.py` | B | Sorts the totals and prints the top K |
| `run_part_a.sh` | A | Runs Steps 1 and 2 |
| `run_part_b.sh` | B | Runs Steps 3 to 6 (needs Part A's output) |
| `run_all.sh` | B | **Main program.** Runs Part A, then Part B |
| `run_hadoop.sh` | A | The same steps on a Hadoop cluster |

## How to run

You need Python 3, plus **Git Bash** on Windows or the Terminal on Mac. On Windows, PowerShell's `bash` starts WSL instead and will fail. In VS Code, open the terminal's drop-down next to **+** and choose **Git Bash**.

```bash
bash run_all.sh                                       # the whole project on the real data
bash run_all.sh data/edge_cases.csv outputs_edge      # test file with bad records
bash run_all.sh data/empty.csv outputs_empty          # test with no data

bash run_part_a.sh                                    # Part A only (Steps 1-2)
bash run_part_b.sh                                    # Part B only (Steps 3-6, after Part A)
```

Results are saved in the `outputs` folder.

You can also run any step by hand, the same way as in Lab 4:

```bash
cat outputs/clean_logs.csv | python mapper_failed_by_host.py
cat outputs/clean_logs.csv | python mapper_failed_by_host.py | sort | python reducer_count.py
```

## How the pipeline works

```
security_logs.csv
   |
   |  Step 1: clean_mapper.py | sort | dedupe_reducer.py
   v
clean_logs.csv (720 clean events)
   |
   |-- Step 2: mapper_event_type.py      | sort | reducer_count.py -> events_by_type.txt
   |-- Step 3: mapper_events_by_host.py  | sort | reducer_count.py -> events_by_host.txt        -> top_k.py 3 -> top3_active_hosts.txt
   |-- Step 4: mapper_failed_by_host.py  | sort | reducer_count.py -> failed_logins_by_host.txt -> top_k.py 3 -> top3_hosts.txt
   |-- Step 5: mapper_failed_by_user.py  | sort | reducer_count.py -> failed_logins_by_user.txt -> top_k.py 3 -> top3_users.txt
   '-- Step 6: mapper_failed_by_hour.py  | sort | reducer_count.py -> failed_logins_by_hour.txt -> top_k.py 5 -> top5_hours.txt
```

`sort` does the job of Hadoop's shuffle and sort: it puts lines with the same key next to each other, so the reducer can add them up.

**The key for each step, and why:**

| Step | Key | Filter | Why |
| --- | --- | --- | --- |
| 1 | the whole cleaned record | | identical records meet, so duplicates can be dropped |
| 2 | event_type | | a total per event type |
| 3 | host | | a total per host, all events |
| 4 | host | failed logins only | failed logins per host |
| 5 | user | failed logins only | failed logins per account |
| 6 | hour window | failed logins only | failed logins per one-hour period |

## Results

**Cleaning:** 721 rows read, 0 rejected, 1 duplicate removed, 1 missing user filled in. That leaves 720 clean events.

**Events by type:** login_failed 226, login_success 221, file_access 158, malware_alert 63, privilege_change 52. Failed logins are the most common event, at 31%.

| Rank | Most active hosts | Events | Most failed logins (host) | Failed | Most failed logins (user) | Failed |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | host-E | 129 | host-F | 43 | carol | 52 |
| 2 | host-D | 126 | host-D | 42 | alice | 46 |
| 3 | host-F | 120 | host-E | 41 | dan | 44 |

- **host-D, host-E and host-F are in both top-3 host lists**, so they are the first hosts to investigate.
- **carol's account has the most failed logins**, 52, which is 6 more than the next user. Her account should be checked for password-guessing.
- dan and eve are tied at 44, so the tie rule puts dan third because "dan" comes first alphabetically.

**Busiest hours:** 131 one-hour windows had at least one failed login, and the highest was 4. 8 hours are tied at 4, so the top 5 shows the 5 earliest. No single hour stands out: failed logins are spread fairly evenly across the week.

## Testing

`data/edge_cases.csv` has 11 records, built from the testing checklist in Lecture 5:

| Record | Problem | What happens |
| --- | --- | --- |
| 1, 2, 3 | none | kept |
| blank line | empty line | skipped |
| 4 | missing user | kept, user set to `unknown` |
| 5 | missing fields (only 5) | rejected |
| 6 | invalid timestamp (`yesterday`) | rejected |
| 7 | invalid event type (`port_scan`) | rejected |
| 8 | extra spaces, capital letters | kept, cleaned to `host-C` and `login_failed` |
| 9 | missing host | rejected |
| 2 again | duplicate | removed |

That leaves 5 clean records. The results match what we worked out by hand:
- **Failed logins by host:** host-A 2, host-B 1, host-C 1.
- **Failed logins by user:** alice 2, dan 1, unknown 1. Record 4's repaired user is counted correctly.

`data/empty.csv` has only the header. The program runs without errors and every result is empty.

## Course techniques used

- **Data cleaning and parsing (Lecture 5):** the `csv` module, checking fields, rejecting or repairing records, and counting accepted and rejected records.
- **MapReduce grouping (Lectures 2 and 4):** mapper, sort, reducer, with a key chosen for each question, and filtering inside the mapper.
- **Top-K (Lecture 6):** totals first, then the top K, with a fixed tie rule.
- **Time windows (Lecture 7):** one-hour tumbling windows.
- **Combiner (Lecture 5):** in `run_hadoop.sh`, `reducer_count.py` is also the combiner. This is safe because sums can be added in any order.

## Tracing one record

Raw line: `1,2026-10-01T06:13:00,host-E,eve,login_failed,10.0.5.25,medium`

1. **`clean_mapper.py`:** all checks pass, so the record is printed unchanged.
2. **`mapper_failed_by_host.py`:** it is a failed login, so it prints `host-E	1`.
3. **`sort`, then `reducer_count.py`:** all host-E lines are added up to `host-E	41`.
4. **`top_k.py`:** host-E is 3rd. Final output: `3	host-E	41`.
5. **Other steps:** the same record also adds 1 to `eve` in Step 5, 1 to host-E's total of 129 in Step 3, and 1 to the window `2026-10-01 06:00` in Step 6.

## Limitations and scaling

- **Skew:** if one host were attacked millions of times, every failed login for that host would go to one reducer, and the whole job would wait for it. To fix it, we would use a combiner, and split the busy key into parts (`host-E#1`, `host-E#2`, and so on) that are added together in a second step (Lecture 5).
- **Combiner:** on a cluster, the combiner adds up counts on each mapper before they cross the network, which reduces the data that has to be moved.
- **Fixed windows:** two failed logins at 09:55 and 10:05 fall into different windows. A sliding window (Lecture 7) would catch them together.
- **Duplicates:** only exact copies are removed. A second copy of an event with one field different, such as another severity, would not be caught. Using the event_id as the key would catch it.
- **Top-K:** this is safe because it runs after the totals are complete. On Hadoop it should use a single reducer, so every total is compared.
- **Local prototype:** we ran the project locally. `run_hadoop.sh` shows how the same scripts would run on a cluster, but we did not run it on one.
