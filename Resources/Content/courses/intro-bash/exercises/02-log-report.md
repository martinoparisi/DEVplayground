---
id: bash-ex-log-report
title: Log report
kind: write
difficulty: intermediate
runtime: bash
lesson: bash-text
skills: bash-text
---
## Description
Standard input contains log lines like `2026-11-22 10:15:02 ERROR disk full`. Print:

1. `errors N` — the number of lines whose level (third field) is `ERROR`;
2. the levels with their counts, most frequent first (ties alphabetically), as `LEVEL count`.

## Objective
Combine awk, sort and uniq in a pipeline.

## Starter
```bash
#!/bin/bash
input=$(cat)
echo "errors 0"
```

## Solution
```bash
#!/bin/bash
input=$(cat)
echo "errors $(printf '%s\n' "$input" | awk '$3 == "ERROR"' | wc -l | tr -d ' ')"
printf '%s\n' "$input" | awk 'NF >= 3 { print $3 }' | sort | uniq -c | sort -k1,1nr -k2,2 | awk '{ print $2, $1 }'
```

## Explanation
Reading stdin once into a variable lets the script reuse it twice. `awk '$3 == "ERROR"'` prints matching lines; `wc -l` counts them. The frequency pipeline sorts by count (numeric, reversed) and then by name (`-k2,2`), and a final `awk` swaps the columns.

## Hints
1. `input=$(cat)` stores all of stdin.
2. `awk '{ print $3 }'` extracts the level column.
3. `sort | uniq -c | sort -k1,1nr -k2,2` orders by count then name.

## Tests
```test name="Mixed levels"
@@stdin
2026-11-22 10:15:02 ERROR disk full
2026-11-22 10:15:03 INFO retry
2026-11-22 10:16:00 WARN slow response
2026-11-22 10:16:30 ERROR timeout
2026-11-22 10:17:00 INFO ok
2026-11-22 10:18:00 DEBUG cache hit
@@expect
errors 2
ERROR 2
INFO 2
DEBUG 1
WARN 1
```
```test name="No errors" hidden
@@stdin
2026-11-22 10:00:00 INFO boot
@@expect
errors 0
INFO 1
```
