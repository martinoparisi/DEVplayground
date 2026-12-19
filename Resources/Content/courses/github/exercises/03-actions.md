---
id: gh-ex-actions
title: A CI workflow
kind: write
difficulty: beginner
runtime: config
lesson: gh-actions
skills: gh-actions
---
## Description
Write `.github/workflows/ci.yml` (here: `ci.yml`) for a Node.js project:

- name `CI`;
- runs on pushes to `main` **and** on pull requests targeting `main`;
- one job `test` on `ubuntu-latest` with a matrix `node: [20, 22]`;
- steps: `actions/checkout@v4`; `actions/setup-node@v4` with `node-version: ${{ matrix.node }}`; `run: npm ci`; `run: npm test`.

## Objective
Write a valid GitHub Actions workflow.

## Starter
```yaml file=ci.yml
name: CI
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - run: npm test
```

## Solution
```yaml file=ci.yml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        node: [20, 22]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node }}
      - run: npm ci
      - run: npm test
```

## Explanation
`on` lists both events with branch filters. The matrix creates one job per Node version, and `${{ matrix.node }}` passes the current value to `setup-node`.

## Hints
1. `on:` needs both `push` and `pull_request`, each with `branches: [main]`.
2. Put the matrix under `strategy: matrix: node: [20, 22]`.
3. The setup step uses `with: node-version: ${{ matrix.node }}`.

## Tests
```test name="Triggers"
@@yaml
name == CI
on.push.branches[0] == main
on.pull_request.branches[0] == main
```
```test name="Matrix job"
@@yaml
jobs.test.runs-on == ubuntu-latest
jobs.test.strategy.matrix.node count 2
jobs.test.strategy.matrix.node[1] == 22
```
```test name="Steps"
@@yaml
jobs.test.steps count 4
jobs.test.steps[0].uses ~ ^actions/checkout@v4$
jobs.test.steps[1].uses ~ ^actions/setup-node@v4$
jobs.test.steps[1].with.node-version ~ matrix\.node
jobs.test.steps[2].run == "npm ci"
jobs.test.steps[3].run == "npm test"
```
