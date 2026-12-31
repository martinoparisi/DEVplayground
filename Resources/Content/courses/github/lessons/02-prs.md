## Feature branches

Teams keep `main` always releasable. Each change happens on its own **feature branch**, gets pushed, and is proposed as a **pull request** (PR): a page on GitHub showing the diff, where teammates review, CI runs tests, and the change is finally merged.

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q --bare hub.git
git clone -q hub.git app && cd app
echo "v1" > app.txt && git add . && git commit -qm "Initial version" && git push -q -u origin main

git switch -q -c feature/search                     # 1. branch from main
echo "search box" > search.txt && git add . && git commit -qm "Add search box"
echo "search results" >> search.txt && git commit -qam "Show search results"
git push -q -u origin feature/search                 # 2. push the branch → open a PR on GitHub

git switch -q main                                   # 3. after approval: merge
git merge -q --no-ff -m "Merge pull request #1 from feature/search" feature/search
git push -q
git log --graph --format=%s | cat
git branch -d feature/search >/dev/null && git push -q origin --delete feature/search
git branch -a | cat
```

## Merge strategies

GitHub offers three buttons, and teams usually pick one:

| Strategy | History on main | Good for |
|----------|----------------|----------|
| **Merge commit** | all branch commits + a merge commit | preserving exact history |
| **Squash and merge** | one commit per PR | a clean, readable main |
| **Rebase and merge** | branch commits replayed linearly | linear history with individual commits |

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q repo && cd repo
echo base > f.txt && git add . && git commit -qm "Base"
git switch -q -c fix/typos
echo "a" >> f.txt && git commit -qam "Fix typo 1"
echo "b" >> f.txt && git commit -qam "Fix typo 2"
git switch -q main
git merge -q --squash fix/typos && git commit -qm "Fix typos (#2)"
git log --format=%s | cat
```

## Reviewing

Good PRs are small, focused and explain *why*. Reviewers comment on lines, request changes or approve; branch protection rules can require approvals and passing checks before merging. Keep your branch current with `git pull --rebase origin main` (or merge main into it) to resolve conflicts before the merge.

```quiz id=gh-pr-q1 type=single skill=gh-prs
? A PR has 14 small "wip" commits. The team wants one tidy commit per feature on main. Which merge option?
+ Squash and merge
- Create a merge commit
- Rebase and merge
- Force-push main
> Squash collapses the PR into a single commit.
```

```quiz id=gh-pr-q2 type=multiple skill=gh-prs
? What makes a pull request easy to review?
+ A small, focused change
+ A description explaining why the change is needed
+ Passing automated checks
- Mixing a refactor, a new feature and formatting changes
> Unrelated changes in one PR hide the important parts.
```

```exercise
gh-ex-feature-branch
```

> [!SUMMARY]
> - Work on feature branches, push them, and open pull requests for review.
> - Merge commit, squash or rebase — choose one convention per repository.
> - Keep PRs small, explain the why, and let CI and reviewers gate merges.
