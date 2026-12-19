---
id: gh-ex-push-pull
title: Push and pull between clones
kind: write
difficulty: beginner
runtime: bash
lesson: gh-remotes
skills: gh-remotes
---
## Description
Write a script that simulates two developers sharing a GitHub repository:

1. create a bare repository `hub.git` (with `main` as the default branch);
2. clone it as `alice`, commit `hello.txt` containing `hello` with the message `Add hello`, and push it (setting the upstream);
3. clone it as `bob`, append `from bob` to `hello.txt`, commit with `Bob's change` and push;
4. in `alice`, pull Bob's change.

Configure a user name and email (globally is fine: HOME is a throwaway folder here). The tests inspect `alice`.

## Objective
Use clone, push -u and pull against a shared remote.

## Starter
```bash
set -e
git config --global user.name "Learner"
git config --global user.email "learner@example.com"
git config --global init.defaultBranch main
```

## Solution
```bash
set -e
git config --global user.name "Learner"
git config --global user.email "learner@example.com"
git config --global init.defaultBranch main

git init -q --bare hub.git

git clone -q hub.git alice
cd alice
echo "hello" > hello.txt
git add hello.txt
git commit -q -m "Add hello"
git push -q -u origin main
cd ..

git clone -q hub.git bob
cd bob
echo "from bob" >> hello.txt
git commit -q -am "Bob's change"
git push -q
cd ..

cd alice
git pull -q
cd ..
```

## Explanation
Both clones point their `origin` at `hub.git`. Bob can push because his clone already contains Alice's commit; Alice's `pull` then fast-forwards her branch to include Bob's commit.

## Hints
1. `git init -q --bare hub.git`, then `git clone -q hub.git alice`.
2. The first push needs `-u origin main`.
3. Return to the parent folder (`cd ..`) between clones.

## Tests
```test name="Alice has both commits"
@@append
cd alice && git log --format=%s | cat && cat hello.txt
@@expect
Bob's change
Add hello
hello
from bob
```
```test name="The hub has the same history" hidden
@@append
git --git-dir=hub.git log --format=%s main | cat
@@expect
Bob's change
Add hello
```
