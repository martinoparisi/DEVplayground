## Automation in the repository

**GitHub Actions** runs **workflows** — YAML files in `.github/workflows/` — on GitHub's machines when events happen: a push, a pull request, a schedule, a manual trigger. The most common use is **continuous integration** (CI): every push and PR is built and tested automatically, and the result appears as a check on the PR.

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test
```

Press **Try it**: the built-in checker parses the YAML and shows its structure (indentation mistakes are reported with their line).

## The anatomy

- `on`: the triggering events (with filters such as `branches`, `paths`, `tags`).
- `jobs`: run in parallel by default; `needs: [build]` creates dependencies.
- `runs-on`: the machine image (`ubuntu-latest`, `macos-latest`, `windows-latest`).
- `steps`: either `uses:` (a reusable **action**, pinned to a version) or `run:` (shell commands).
- `with:` passes inputs to an action; `env:` sets environment variables.

## Matrices and secrets

A **matrix** runs the same job for several configurations; **secrets** (set in the repository settings) are injected without ever appearing in logs:

```yaml
name: Test matrix
on: [push]
jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest]
        python: ["3.12", "3.13"]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python }}
      - run: pip install -r requirements.txt && pytest
  deploy:
    needs: test
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
      - run: ./deploy.sh
        env:
          API_TOKEN: ${{ secrets.API_TOKEN }}
```

This creates four test jobs (2 OS × 2 Python versions) and a deploy job that runs only on `main` after all tests pass.

> [!WARNING] Workflow security
> Pin third-party actions to a version (or a commit SHA), give workflows the minimum `permissions`, and be careful with `pull_request_target` — code from forks must never see your secrets.

```quiz id=gh-act-q1 type=single skill=gh-actions
? Where do workflow files live?
+ `.github/workflows/*.yml`
- `actions/*.json`
- `.git/hooks/`
- `workflows.yml` at the repository root
> GitHub discovers workflows only in .github/workflows.
```

```quiz id=gh-act-q2 type=single skill=gh-actions
? A matrix has `node: [20, 22, 24]` and `os: [ubuntu-latest, windows-latest]`. How many jobs run?
+ 6
- 5
- 3
- 2
> Every combination: 3 × 2.
```

```exercise
gh-ex-actions
```

> [!SUMMARY]
> - Workflows in `.github/workflows/` react to events (`on:`) and run jobs of steps.
> - Steps `uses:` versioned actions or `run:` commands; `needs`/`if` control order and conditions.
> - Matrices multiply configurations; secrets stay out of code and logs.
