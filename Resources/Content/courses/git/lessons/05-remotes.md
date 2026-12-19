## Remotes

A **remote** is another copy of the repository, usually on a server such as GitHub, GitLab or a company server. Your local repository and the remote exchange commits explicitly — nothing syncs on its own.

```bash norun
git clone https://github.com/user/project.git   # copy a repository (remote named "origin")
git remote -v                                   # list remotes
git fetch                                       # download new commits, don't change your branches
git pull                                        # fetch + merge into the current branch
git push                                        # upload your commits
git push -u origin feature/search               # first push of a new branch
```

`origin/main` is a **remote-tracking branch**: your local record of where `main` was on the remote at the last fetch.

> [!NOTE] Why push can be rejected
> If someone pushed commits you don't have, your push is rejected (non-fast-forward). `git pull` first, resolve any conflicts, then push. Never "fix" this with `git push --force` on a shared branch.

## The pull-request workflow

Most teams never commit directly to `main`:

1. Create a branch: `git switch -c fix/empty-cart`.
2. Commit focused changes; push the branch.
3. Open a **pull request** (merge request) on the hosting service.
4. Automated tests run (CI); teammates **review** the diff and comment.
5. Address feedback with more commits; when approved, merge.

Pull requests turn every change into a reviewed, tested, documented unit — even on personal projects, opening a PR against yourself is a good habit.

## Keep secrets out

Anything committed and pushed should be considered public and permanent: deleting it in a later commit leaves it in history. Never commit API keys, passwords, `.env` files or private keys. Put them in `.gitignore` and use environment variables or a secrets manager. If a secret is pushed, **rotate it immediately** — removing it from history is not enough.

```quiz id=git-remote-q1 type=single skill=git-remote
? What is the difference between `git fetch` and `git pull`?
+ `fetch` only downloads; `pull` downloads and merges into your current branch
- They are identical
- `fetch` uploads, `pull` downloads
> `pull` = `fetch` + merge (or rebase).
```

```quiz id=git-remote-q2 type=single skill=git-remote
? You accidentally pushed an API key. What is the most important action?
+ Revoke/rotate the key immediately
- Delete the file in a new commit
- Make the repository private
> History and forks may already contain it; only rotation makes the leaked key useless.
```

```quiz id=git-remote-q3 type=multiple skill=git-remote
? What happens in a typical pull request? Select all that apply.
+ Teammates review the changes
+ Automated tests run on the branch
- The branch is merged without review
+ Feedback is addressed with new commits
> Review and CI before merging are the point of PRs.
```

```exercise
git-ex-ignore
```

> [!SUMMARY]
> - Remotes are other copies; `clone`, `fetch`, `pull`, `push` move commits between them.
> - Work on branches and merge through reviewed pull requests.
> - Never commit secrets; ignore them and rotate any that leak.
