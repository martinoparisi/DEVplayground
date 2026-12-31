## A first repository

This example runs **real Git** inside the sandbox, in a temporary folder that is deleted afterwards. Press **Try it**:

```bash
set -e
git init -q -b main demo && cd demo
git config user.name "Learner"
git config user.email "learner@example.com"

echo "# Shopping list" > README.md
git status --short
git add README.md
git commit -q -m "Add README"

echo "- milk" >> README.md
git status --short
git commit -q -am "Add milk"
git log --oneline | wc -l | tr -d ' '
```

`git status --short` prints `??` for untracked and ` M` for modified files. `git commit -am` stages every **tracked** modified file and commits in one step (it does not add new, untracked files).

> [!NOTE] Identity
> Every commit records an author. On your own machine you set it once with `git config --global user.name "Your Name"` and `git config --global user.email you@example.com`.

## Good commits

A commit should be **one logical change** with a message that explains it. Conventions that work well:

- Summary line in the imperative mood, about 50 characters: *"Add search to product list"*, not *"added stuff"*.
- If needed, a blank line and a body explaining **why**, not how — the diff already shows how.
- Commit often, but don't commit broken code to shared branches.

Many teams use **Conventional Commits**: `feat: add search`, `fix: handle empty cart`, `docs: explain setup`.

## Reading history

```bash norun
git log                    # full history, newest first
git log --oneline --graph  # compact, with branch graph
git show a1b2c3d           # one commit: message and diff
git diff                   # working directory vs staging area
git diff --staged          # staging area vs last commit
git blame app.py           # who last changed each line
```

`git diff` output marks removed lines with `-` and added lines with `+`.

```bash
set -e
git init -q -b main d && cd d
git config user.name L; git config user.email l@example.com
printf 'apples\npears\n' > list.txt
git add list.txt && git commit -q -m "Start list"
printf 'apples\nplums\n' > list.txt
git diff | tail -n 3
```

```quiz id=git-commit-q1 type=single skill=git-commit
? Which is the best commit message?
- `changes`
- `fixed it`
+ `Fix total when the cart is empty`
- `Update app.py, cart.py and tests`
> Imperative, specific and about the *what/why* of the change.
```

```quiz id=git-commit-q2 type=single skill=git-commit
? After editing a staged file again, what does `git diff --staged` show?
+ Only the changes that are staged
- All changes including the newest edits
- Nothing
> `--staged` compares the staging area with the last commit; `git diff` shows unstaged edits.
```

```quiz id=git-commit-q3 type=truefalse skill=git-commit
? `git commit -am "msg"` also commits brand-new untracked files.
= false
> `-a` stages modified and deleted tracked files only; new files need `git add`.
```

```exercise
git-ex-first-commits
```

> [!SUMMARY]
> - `git init`, `git add`, `git commit -m` create history; `-am` commits tracked changes.
> - One logical change per commit, imperative summary line.
> - Inspect with `git log --oneline`, `git show`, `git diff [--staged]`.
