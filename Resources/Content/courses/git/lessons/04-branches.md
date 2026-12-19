## Branches are pointers

A **branch** is a movable label pointing at a commit. Creating one is instant and costs nothing. When you commit, the current branch moves forward to the new commit. Branches let you develop a feature or try an idea without disturbing `main`.

```bash norun
git switch -c feature/search   # create and switch
git switch main                # back to main
git branch                     # list branches (* marks the current one)
git branch -d feature/search   # delete a merged branch
```

(`git checkout -b name` is the older equivalent of `git switch -c name`.)

## Merging

When the feature is ready, merge it into `main`:

```bash
set -e
git init -q -b main m && cd m
git config user.name L; git config user.email l@example.com
echo "home" > page.txt && git add . && git commit -q -m "Home page"

git switch -q -c feature
echo "search" >> page.txt && git commit -q -am "Add search"

git switch -q main
git merge -q feature
git log --oneline | cat
```

Because `main` had no new commits since `feature` started, Git simply moved `main` forward — a **fast-forward** merge. If both branches have new commits, Git performs a **three-way merge** using the common ancestor and creates a **merge commit** with two parents.

## Conflicts

A conflict happens when both branches changed the **same lines** of a file. Git stops and marks the file:

```text
<<<<<<< HEAD
color = red
=======
color = blue
>>>>>>> idea
```

The part between `<<<<<<<` and `=======` is your branch; between `=======` and `>>>>>>>` the incoming branch. To resolve:

1. Edit the file to the correct final content and remove the markers.
2. `git add` the file to mark it resolved.
3. `git commit` to complete the merge (or `git merge --abort` to cancel).

```bash
set -e
git init -q -b main c && cd c
git config user.name L; git config user.email l@example.com
echo "color = gray" > settings.txt && git add . && git commit -q -m base
git switch -q -c idea && echo "color = blue" > settings.txt && git commit -q -am blue
git switch -q main && echo "color = red" > settings.txt && git commit -q -am red
git merge idea > /dev/null || echo "conflict!"
grep -c '^<<<<<<<' settings.txt
echo "color = purple" > settings.txt
git add settings.txt && git commit -q -m "Merge idea: purple"
git log --oneline | head -1 | cut -d' ' -f2-
```

Practise the same flow visually in **Git Lab** — mission "Resolve a merge conflict".

> [!TIP] Keep branches short-lived
> The longer a branch lives, the more it diverges and the bigger the conflicts. Merge small changes often.

```quiz id=git-branch-q1 type=single skill=git-branch
? `main` has no new commits since `feature` branched off. What does `git merge feature` on main do?
+ Fast-forwards `main` to `feature`'s commit
- Creates a merge commit with two parents
- Reports a conflict
> With no divergence, Git just moves the pointer.
```

```quiz id=git-branch-q2 type=single skill=git-branch
? After fixing the conflict markers in a file, what tells Git the conflict is resolved?
+ `git add file`
- Saving the file
- `git status`
> Staging the file marks it resolved; then commit to finish the merge.
```

```quiz id=git-branch-q3 type=truefalse skill=git-branch
? Creating a branch copies all files in the project.
= false
> A branch is just a pointer to a commit; creating one is instant.
```

```exercise
git-ex-branch-merge
```

> [!SUMMARY]
> - Branches are cheap pointers; `git switch -c` creates one.
> - Merges are fast-forward (no divergence) or three-way (merge commit).
> - Resolve conflicts by editing, `git add`, `git commit` — or `git merge --abort`.
