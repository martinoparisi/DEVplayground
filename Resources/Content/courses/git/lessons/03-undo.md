## Which situation are you in?

Undoing depends on **where** the unwanted change is:

| Situation | Command | Effect |
|-----------|---------|--------|
| Edited a file, not staged, want it back | `git restore file` | Working file ← staged/committed version |
| Staged by mistake | `git restore --staged file` | Unstage; your edits stay in the file |
| Last commit message wrong (not pushed) | `git commit --amend -m "…"` | Replaces the last commit |
| A commit was wrong, already shared | `git revert <hash>` | New commit that reverses it |
| Throw away local commits (not shared) | `git reset --hard <hash>` | Moves branch back; **discards** work |

```bash
set -e
git init -q -b main u && cd u
git config user.name L; git config user.email l@example.com
echo "v1" > app.txt && git add app.txt && git commit -q -m "v1"

echo "oops" > app.txt
git restore app.txt
cat app.txt

echo "v2" > app.txt && git commit -q -am "v2"
git revert --no-edit HEAD > /dev/null
cat app.txt
git log --oneline | wc -l | tr -d ' '
```

`git revert HEAD` created a **third** commit that undoes "v2", so the file is back to `v1` and the history still shows what happened.

## revert vs reset

- **revert** adds history. Safe on shared branches: nobody's copy breaks.
- **reset** rewrites history by moving the branch pointer. Fine for local commits nobody else has; harmful for pushed commits, because teammates' histories no longer match.

> [!WARNING] Destructive commands
> `git reset --hard`, `git checkout -- file`, `git restore file` and `git clean -fd` discard uncommitted work **permanently**. Git can't recover changes that were never committed. When unsure, `git stash` first — it saves your changes aside.

## The safety net: reflog

Git keeps a log of where `HEAD` has been (`git reflog`). Commits that "disappeared" after a reset are usually still reachable there for a while:

```bash norun
git reflog                  # find the hash before the mistake
git reset --hard HEAD@{2}   # go back to it
```

## Ignoring files

A `.gitignore` file lists patterns Git should never track: build outputs, dependencies, editor files — and **secrets**:

```text
node_modules/
build/
*.log
.env
```

```quiz id=git-undo-q1 type=single skill=git-undo
? A bad commit is already on the shared `main` branch. How do you undo it?
+ `git revert <hash>`
- `git reset --hard HEAD~1` and push
- Delete the repository
> Revert adds a reversing commit without rewriting shared history.
```

```quiz id=git-undo-q2 type=single skill=git-undo
? You ran `git add config.json` by mistake but want to keep your edits. Which command?
+ `git restore --staged config.json`
- `git restore config.json`
- `git reset --hard`
> `--staged` only unstages; plain `restore` would discard the edits.
```

```quiz id=git-undo-q3 type=multiple skill=git-undo
? Which commands can permanently lose uncommitted changes? Select all that apply.
+ `git reset --hard`
+ `git restore file.txt`
+ `git clean -fd`
- `git status`
> Commit or stash before running them.
```

```exercise
git-ex-undo
```

> [!SUMMARY]
> - `restore` for files, `restore --staged` to unstage, `--amend` for the last local commit.
> - `revert` for shared history; `reset` only for local, unshared commits.
> - Uncommitted work deleted by `reset --hard`/`restore`/`clean` is gone; `reflog` only saves commits.
> - `.gitignore` keeps generated files and secrets out.
