---
id: git-ex-undo
title: Undo without losing history
kind: write
difficulty: intermediate
runtime: bash
lesson: git-undo
skills: git-undo
---
## Description
The script below sets up a repository whose **last commit** introduced a bug (`price = 0`). Below the marked line, undo that commit **the safe way for shared history** — with a new commit — so that:

- `shop.txt` contains `price = 10` again;
- the history keeps all three commits (the bad commit is still visible, plus your fix).

Don't edit the setup part.

## Objective
Choose revert over reset for published commits.

## Starter
```bash
set -e
git init -q -b main repo && cd repo
git config user.name L; git config user.email l@example.com
echo "price = 10" > shop.txt && git add . && git commit -q -m "Set price"
echo "price = 0" > shop.txt && git commit -q -am "Change price"
# ---- your commands below this line ----
```

## Solution
```bash
set -e
git init -q -b main repo && cd repo
git config user.name L; git config user.email l@example.com
echo "price = 10" > shop.txt && git add . && git commit -q -m "Set price"
echo "price = 0" > shop.txt && git commit -q -am "Change price"
# ---- your commands below this line ----
git revert --no-edit HEAD > /dev/null
```

## Explanation
`git revert HEAD` creates a new commit that applies the inverse of the last one. History grows from two to three commits, and anyone who already pulled the bad commit can simply pull the fix. `--no-edit` accepts the default message.

## Hints
1. A reset would remove the bad commit from history — not allowed here.
2. Which command creates a *new* commit that undoes another?
3. `git revert --no-edit HEAD`.

## Tests
```test name="File is fixed"
@@append
cat shop.txt
@@expect
price = 10
```
```test name="History has three commits"
@@append
git log --oneline | wc -l | tr -d ' '
@@expect
3
```
```test name="Bad commit still visible"
@@append
git log --format=%s | grep -c "Change price"
@@expect
2
```
