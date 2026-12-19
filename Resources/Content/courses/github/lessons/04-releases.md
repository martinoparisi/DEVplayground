## Tags mark versions

A **tag** is a named pointer to a commit that never moves — perfect for versions. Use **annotated** tags for releases (they store an author, date and message) and **semantic versioning**: `MAJOR.MINOR.PATCH` (breaking change . new feature . bug fix).

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q --bare hub.git
git clone -q hub.git lib && cd lib
echo "v1" > lib.txt && git add . && git commit -qm "First release"
git tag -a v1.0.0 -m "Version 1.0.0"
echo "fix" >> lib.txt && git commit -qam "Fix rounding bug"
git tag -a v1.0.1 -m "Version 1.0.1"
echo "feature" >> lib.txt && git commit -qam "Add CSV export"
git push -q -u origin main --follow-tags            # tags are not pushed by default
git tag --sort=-v:refname | cat
git describe --tags                                 # latest tag + commits since + short hash
git log --format=%s v1.0.0..v1.0.1 | cat            # what changed between two releases
```

On GitHub a **release** is created from a tag, with notes (often generated from the merged PRs) and downloadable assets such as binaries.

## Collaboration features

- **Issues**: bug reports and tasks, with labels, assignees and milestones. A PR description containing `Fixes #42` closes issue 42 when merged.
- **Forks**: your own copy of someone else's repository; you push to the fork and open a PR back to the original ("upstream").
- **Branch protection / rulesets**: require reviews and passing checks before merging into `main`, forbid force pushes.
- **CODEOWNERS**: automatically request reviews from the owners of the files a PR touches.
- **Templates**: `.github/ISSUE_TEMPLATE/` and `.github/pull_request_template.md` standardise what people write.

## The gh command line

The official `gh` CLI does all of this from the terminal (it needs network access and a login, so try it on your own machine):

```bash norun
gh auth login
gh repo create my-app --private --source . --push
gh issue create --title "Search is slow" --label bug
gh pr create --fill --base main
gh pr checks --watch
gh pr merge --squash --delete-branch
gh release create v1.1.0 --generate-notes
```

```quiz id=gh-rel-q1 type=single skill=gh-releases
? A release adds a new feature without breaking existing users. Current version 2.4.1. Next version?
+ 2.5.0
- 3.0.0
- 2.4.2
- 2.4.1.1
> New backwards-compatible features bump MINOR and reset PATCH.
```

```quiz id=gh-rel-q2 type=truefalse skill=gh-releases
? `git push` sends your tags to the remote automatically.
= false
> Push tags explicitly (`git push origin v1.0.0`) or with `--follow-tags`.
```

```exercise
gh-ex-release-tag
```

> [!SUMMARY]
> - Annotated tags + semantic versioning mark releases; push them explicitly.
> - Issues, forks, branch protection, CODEOWNERS and templates organise collaboration.
> - The `gh` CLI scripts repositories, PRs, checks and releases.
