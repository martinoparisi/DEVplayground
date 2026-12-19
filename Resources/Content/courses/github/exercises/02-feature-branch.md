---
id: gh-ex-feature-branch
title: Rebase a feature branch
kind: write
difficulty: intermediate
runtime: bash
lesson: gh-prs
skills: gh-prs
---
## Description
In a new repository `app` (branch `main`):

1. commit `app.txt` (`v1`) with message `Initial commit`;
2. create branch `feature/login` and commit `login.txt` (`login form`) with message `Add login form`;
3. switch back to `main` and commit `README.md` (`# App`) with message `Add README` (main moved on while you worked);
4. **rebase** `feature/login` onto `main`;
5. merge it into `main` as a **fast-forward** (`git merge --ff-only`) and delete the branch.

The result must be a linear history.

## Objective
Keep a feature branch up to date with rebase and merge it linearly.

## Starter
```bash
set -e
git config --global user.name "Learner"; git config --global user.email "learner@example.com"; git config --global init.defaultBranch main
git init -q app && cd app
```

## Solution
```bash
set -e
git config --global user.name "Learner"; git config --global user.email "learner@example.com"; git config --global init.defaultBranch main
git init -q app && cd app
echo "v1" > app.txt && git add app.txt && git commit -q -m "Initial commit"

git switch -q -c feature/login
echo "login form" > login.txt && git add login.txt && git commit -q -m "Add login form"

git switch -q main
echo "# App" > README.md && git add README.md && git commit -q -m "Add README"

git switch -q feature/login
git rebase -q main

git switch -q main
git merge -q --ff-only feature/login
git branch -q -d feature/login
```

## Explanation
Rebasing replays the feature commit on top of the new `main`, so `main` can simply move forward to it (`--ff-only` refuses anything else). No merge commit is created and history stays a straight line.

## Hints
1. Make the three commits in the order described, switching branches with `git switch`.
2. On the feature branch run `git rebase main`.
3. Back on main: `git merge --ff-only feature/login`, then `git branch -d feature/login`.

## Tests
```test name="Linear history"
@@append
git log --format=%s | cat
git rev-list --merges --count HEAD
git branch --format='%(refname:short)' | cat
@@expect
Add login form
Add README
Initial commit
0
main
```
