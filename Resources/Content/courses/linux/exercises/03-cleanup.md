---
id: lx-ex-cleanup
title: Clean up and archive logs
kind: write
difficulty: intermediate
runtime: bash
lesson: lx-search
skills: lx-search
---
## Description
The tests create a `logs` tree containing `.log` files (some empty, some with spaces in their names) and other files. Write a function `archive_logs` that:

1. deletes every **empty** `.log` file under `logs` (any depth);
2. creates `logs.tar.gz` containing the remaining `.log` files (paths as found by `find logs …`);
3. prints the number of archived files as `archived N`.

Don't touch non-`.log` files. Handle names with spaces.

## Objective
Combine find tests, deletion and tar with safe file-name handling.

## Starter
```bash
archive_logs() {
    tar -czf logs.tar.gz logs
    echo "archived 0"
}
```

## Solution
```bash
archive_logs() {
    find logs -type f -name '*.log' -empty -delete
    find logs -type f -name '*.log' -print0 | tr '\0' '\n' | sort > .list
    tar -czf logs.tar.gz -T .list
    echo "archived $(wc -l < .list | tr -d ' ')"
    rm -f .list
}
```

## Explanation
`-empty -delete` removes empty logs in one pass. The remaining names are collected (sorted for a stable archive order) and passed to `tar -T` (a file list), which avoids word-splitting problems with spaces.

## Hints
1. `find logs -type f -name '*.log' -empty -delete`.
2. Build a list of the remaining `.log` files and give it to `tar -czf logs.tar.gz -T list`.
3. Count the lines of the list.

## Tests
```test name="Archive contents"
@@append
mkdir -p "logs/app/old runs" logs/db
echo "started" > logs/app/app.log; : > logs/app/empty.log; echo "x" > "logs/app/old runs/run 1.log"
echo "q" > logs/db/db.log; : > logs/db/nothing.log; echo "keep" > logs/db/notes.txt
archive_logs
tar -tzf logs.tar.gz | sort
find logs -type f | sort
@@expect
archived 3
logs/app/app.log
logs/app/old runs/run 1.log
logs/db/db.log
logs/app/app.log
logs/app/old runs/run 1.log
logs/db/db.log
logs/db/notes.txt
```
