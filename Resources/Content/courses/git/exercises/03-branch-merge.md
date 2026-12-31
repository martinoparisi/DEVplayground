---
id: git-ex-branch-merge
title: Feature branch and merge
kind: write
difficulty: intermediate
runtime: bash
lesson: git-branches
skills: git-branch
---
## Description
Starting after the setup lines:

1. create and switch to a branch `feature/footer`;
2. append the line `footer` to `index.txt` and commit it with message `Add footer`;
3. switch back to `main` and merge the branch;
4. delete the merged branch.

## Objective
Use the branch → commit → merge → delete workflow.

## Starter
```bash
set -e
git init -q -b main site && cd site
git config user.name L; git config user.email l@example.com
echo "header" > index.txt && git add . && git commit -q -m "Add header"
# ---- your commands below this line ----
```

## Solution
```bash
set -e
git init -q -b main site && cd site
git config user.name L; git config user.email l@example.com
echo "header" > index.txt && git add . && git commit -q -m "Add header"
# ---- your commands below this line ----
git switch -q -c feature/footer
echo "footer" >> index.txt
git commit -q -am "Add footer"
git switch -q main
git merge -q feature/footer
git branch -q -d feature/footer
```

## Explanation
Because `main` didn't move while the feature was developed, the merge is a fast-forward. `git branch -d` only deletes branches that are fully merged — a built-in safety check.

## Hints
1. `git switch -c feature/footer` creates and switches.
2. Append with `echo "footer" >> index.txt`, then `git commit -am "Add footer"`.
3. `git switch main`, `git merge feature/footer`, `git branch -d feature/footer`.

## Tests
```test name="Main has the footer"
@@append
git branch --show-current; cat index.txt
@@expect
main
header
footer
```
```test name="Branch deleted"
@@append
git branch --format='%(refname:short)'
@@expect
main
```
```test name="Footer commit on main"
@@append
git log --format=%s -1
@@expect
Add footer
```
