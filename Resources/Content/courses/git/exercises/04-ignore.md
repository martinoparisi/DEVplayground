---
id: git-ex-ignore
title: Keep secrets out
kind: fix
difficulty: beginner
runtime: bash
lesson: git-remotes
skills: git-remote, git-undo
---
## Description
This script commits everything in the folder — including `.env` (with an API key) and the `build/` folder. Fix it so that:

- a `.gitignore` ignores `.env` and `build/`, and is itself committed;
- `.env` and `build/` are **never** committed;
- `app.py` is committed.

## Objective
Use .gitignore to keep secrets and generated files out of history.

## Starter
```bash
set -e
git init -q -b main app && cd app
git config user.name L; git config user.email l@example.com
echo 'print("hi")' > app.py
echo "API_KEY=sk-secret-123" > .env
mkdir build && echo "binary" > build/out.bin

git add .
git commit -q -m "Initial commit"
```

## Solution
```bash
set -e
git init -q -b main app && cd app
git config user.name L; git config user.email l@example.com
echo 'print("hi")' > app.py
echo "API_KEY=sk-secret-123" > .env
mkdir build && echo "binary" > build/out.bin

printf '.env\nbuild/\n' > .gitignore
git add .
git commit -q -m "Initial commit"
```

## Explanation
Patterns in `.gitignore` are excluded by `git add .`. It must exist **before** the files are added: once a file is committed, ignoring it later doesn't remove it from history.

## Hints
1. Create `.gitignore` before `git add .`.
2. One pattern per line: `.env` and `build/`.
3. `printf '.env\nbuild/\n' > .gitignore`.

## Tests
```test name="Committed files"
@@append
git ls-files | sort
@@expect
.gitignore
app.py
```
```test name="Secret never in history"
@@append
git log --all --format=%H | while read c; do git ls-tree -r --name-only "$c"; done | grep -c '^\.env$' || true
@@expect
0
```
