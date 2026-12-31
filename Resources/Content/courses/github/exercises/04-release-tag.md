---
id: gh-ex-release-tag
title: Tag releases
kind: write
difficulty: beginner
runtime: bash
lesson: gh-releases
skills: gh-releases
---
## Description
In a new repository `lib` (branch `main`) make three commits — `Initial version`, `Fix bug`, `Add feature` — and create **annotated** tags so that:

- `v1.0.0` points to `Initial version` (message `Release 1.0.0`);
- `v1.0.1` points to `Fix bug` (message `Release 1.0.1`);
- `v1.1.0` points to `Add feature` (message `Release 1.1.0`).

## Objective
Create annotated tags at the right commits.

## Starter
```bash
set -e
git config --global user.name "Learner"; git config --global user.email "learner@example.com"; git config --global init.defaultBranch main
git init -q lib && cd lib
```

## Solution
```bash
set -e
git config --global user.name "Learner"; git config --global user.email "learner@example.com"; git config --global init.defaultBranch main
git init -q lib && cd lib
echo "1" > lib.txt && git add lib.txt && git commit -q -m "Initial version"
git tag -a v1.0.0 -m "Release 1.0.0"
echo "2" >> lib.txt && git commit -q -am "Fix bug"
git tag -a v1.0.1 -m "Release 1.0.1"
echo "3" >> lib.txt && git commit -q -am "Add feature"
git tag -a v1.1.0 -m "Release 1.1.0"
```

## Explanation
`git tag -a name -m message` creates an annotated tag object pointing at the current commit, so tagging right after each commit marks each release precisely.

## Hints
1. Commit, then tag immediately with `git tag -a v1.0.0 -m "Release 1.0.0"`.
2. Repeat for the other two commits.
3. Check with `git tag -n` or `git show v1.0.1`.

## Tests
```test name="Tags point to the right commits"
@@append
for t in v1.0.0 v1.0.1 v1.1.0; do echo "$t $(git log -1 --format=%s $t) $(git cat-file -t $t)"; done
@@expect
v1.0.0 Initial version tag
v1.0.1 Fix bug tag
v1.1.0 Add feature tag
```
```test name="Describe" hidden
@@append
git describe --tags
git tag -n1 v1.0.1 | tr -s ' '
@@expect
v1.1.0
v1.0.1 Release 1.0.1
```
