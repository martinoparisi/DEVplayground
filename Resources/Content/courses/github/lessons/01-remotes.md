## Git is distributed, GitHub is a meeting point

Every clone of a Git repository is complete: full history, all branches. GitHub hosts a copy everyone agrees to share — the **remote**, conventionally named `origin`. You work locally, then **push** your commits to the remote and **pull** other people's commits from it.

Here the "GitHub" side is a local **bare repository** (a repository without a working folder, exactly what servers store). The Git commands are the same ones you'd use with `https://github.com/...` URLs:

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"
git config --global init.defaultBranch main

git init -q --bare github.git                     # plays the role of the GitHub repository

git clone -q github.git ada && cd ada              # Ada clones it
echo "# Shop" > README.md
git add README.md && git commit -q -m "Add README"
git push -q -u origin main                        # -u: remember origin/main as upstream
cd ..

git clone -q github.git linus && cd linus          # Linus clones the same repository
git log --oneline | cat
echo "Shipping: 2 days" >> README.md
git commit -q -am "Document shipping"
git push -q
cd ../ada
git pull -q                                       # Ada receives Linus' commit
git log --format='%s (%an)' | cat
```

## The everyday commands

| Command | Does |
|---------|------|
| `git clone URL` | copy a repository and set `origin` |
| `git remote -v` | list remotes and their URLs |
| `git fetch` | download new commits, don't touch your files |
| `git pull` | fetch + integrate into the current branch |
| `git push` | upload your commits to the remote |
| `git status -sb` | shows "ahead 2" / "behind 1" relative to the upstream |

## When histories diverge

If someone pushed while you were committing, `git push` is **rejected**: the remote has commits you don't have. Pull first (merging or rebasing your work on top), then push. `git pull --rebase` replays your local commits on top of the remote ones and keeps history linear:

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q --bare hub.git
git clone -q hub.git a && (cd a && echo 1 > a.txt && git add . && git commit -qm "A1" && git push -q -u origin main)
git clone -q hub.git b
(cd a && echo 2 >> a.txt && git commit -qam "A2" && git push -q)
cd b
echo "b" > b.txt && git add . && git commit -qm "B1"
git push -q 2>/dev/null || echo "push rejected: the remote has new commits"
git pull -q --rebase
git push -q
git log --format=%s | cat
```

```quiz id=gh-remote-q1 type=single skill=gh-remotes
? Your push is rejected because the remote has commits you don't have. What do you do?
+ Pull (merge or rebase) the remote changes, then push again
- Push with --force to overwrite the remote
- Delete your local repository
- Wait: GitHub merges automatically
> Integrate first; force-pushing would erase other people's work.
```

```quiz id=gh-remote-q2 type=single skill=gh-remotes
? What's the difference between `git fetch` and `git pull`?
+ fetch only downloads; pull downloads and integrates into your branch
- fetch uploads, pull downloads
- They are identical
- pull only works on GitHub
> pull = fetch + merge (or rebase).
```

```exercise
gh-ex-push-pull
```

> [!SUMMARY]
> - `origin` is the shared remote; `clone`, `fetch`, `pull`, `push` sync with it.
> - `push -u` sets the upstream; `status -sb` shows ahead/behind.
> - Rejected push → pull (preferably `--rebase`) → push. Never force-push shared branches.
