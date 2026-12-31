## The problem

Without version control, projects collect files like `report_final.docx`, `report_final_v2_REAL.docx`. Nobody knows what changed, when, or why — and going back to "the version that worked yesterday" is guesswork. **Git** records the history of a project as a series of **snapshots**, so you can see every change, return to any point, and work in parallel with others without overwriting each other.

## Snapshots, not differences

Each **commit** is a snapshot of all tracked files at a moment, plus metadata: author, date, message, and a pointer to its **parent** commit. Commits are identified by a hash such as `a1b2c3d`. Following parent pointers backwards gives the project's history.

```text
a1b2c3d  Add README          ← first commit (no parent)
   ↑
e4f5a6b  Add login page      ← parent: a1b2c3d
   ↑
9c8d7e6  Fix password check  ← parent: e4f5a6b   (HEAD → main)
```

`HEAD` is "where you are now" — normally the latest commit of the current branch.

## The three areas

Git separates **what you are editing** from **what you will commit**:

| Area | What it holds | Moves forward with |
|------|---------------|--------------------|
| Working directory | Your files as they are on disk | Editing |
| Staging area (index) | The exact content of the next commit | `git add` |
| Repository | Committed snapshots | `git commit` |

The staging area lets you commit *part* of your work: fix two unrelated bugs, then stage and commit each fix separately so history stays understandable.

```bash norun
git status        # what changed, what's staged
git add app.py    # stage this file's current content
git commit -m "Fix rounding of totals"
```

## Reading git status

`git status` is the command you will run most. Files can be:

- **untracked** — new, Git isn't following them yet;
- **modified** — changed since the last commit, not staged;
- **staged** — will be in the next commit;
- **clean** — identical to the last commit.

Try it in the **Git Lab** (Playground › Git Lab): run `git init`, create a file with `echo "hi" > notes.txt`, and watch it move from the working directory to the staging area and into the repository as you `git add` and `git commit`. The panels at the bottom show the three areas live.

```quiz id=git-intro-q1 type=single skill=git-model
? You edited `a.py` and `b.py` but want to commit only the change to `a.py`. What do you do?
+ `git add a.py`, then `git commit`
- `git commit a.py b.py`, then undo `b.py`
- Copy `b.py` elsewhere first
> The staging area exists precisely to choose what goes into the next commit.
```

```quiz id=git-intro-q2 type=multiple skill=git-model
? What does a commit contain? Select all that apply.
+ A snapshot of the tracked files
+ A message, author and date
+ A reference to its parent commit(s)
- A copy of the staging area of every other branch
> Commits are snapshots with metadata linked into a history graph.
```

```quiz id=git-intro-q3 type=truefalse skill=git-model
? A newly created file is included in the next commit automatically.
= false
> New files are untracked until you `git add` them.
```

> [!SUMMARY]
> - Git stores history as linked snapshots (commits); `HEAD` marks where you are.
> - Working directory → `git add` → staging area → `git commit` → repository.
> - `git status` tells you which area each change is in.
