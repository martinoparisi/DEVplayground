---
id: git-ex-first-commits
title: First commits with real Git
kind: write
difficulty: beginner
runtime: bash
lesson: git-commits
skills: git-commit
---
## Description
Write a Bash script that uses **real Git** (in a sandboxed temporary folder) to:

1. create a repository in a new folder `project` with branch `main` and enter it;
2. set the user name and email (any values);
3. create `README.md` containing `# Project` and commit it with the message `Add README`;
4. create `notes.txt` containing `first note` and commit it with the message `Add notes`.

The tests then inspect your repository.

## Objective
Run the init → add → commit cycle from the command line.

## Starter
```bash
set -e
# 1. git init ...
```

## Solution
```bash
set -e
git init -q -b main project
cd project
git config user.name "Learner"
git config user.email "learner@example.com"

echo "# Project" > README.md
git add README.md
git commit -q -m "Add README"

echo "first note" > notes.txt
git add notes.txt
git commit -q -m "Add notes"
```

## Explanation
`git init -b main` names the first branch. Each file is staged with `git add` and recorded with `git commit -m`. The repository's identity must be configured before committing.

## Hints
1. `git init -q -b main project` then `cd project`.
2. Configure identity with `git config user.name "..."` and `git config user.email "..."`.
3. For each file: write it with `echo ... > file`, `git add file`, `git commit -q -m "message"`.

## Tests
```test name="Two commits with the right messages"
@@append
git log --reverse --format=%s
@@expect
Add README
Add notes
```
```test name="Clean working tree"
@@append
git status --porcelain | wc -l | tr -d ' '
@@expect
0
```
```test name="README content"
@@append
git show HEAD:README.md
@@expect
# Project
```
