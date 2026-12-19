---
id: gh-ex-actions
title: Un workflow di CI
---
## Description
Scrivi `.github/workflows/ci.yml` (qui: `ci.yml`) per un progetto Node.js:

- nome `CI`;
- viene eseguito sui push verso `main` **e** sulle pull request verso `main`;
- un job `test` su `ubuntu-latest` con una matrice `node: [20, 22]`;
- step: `actions/checkout@v4`; `actions/setup-node@v4` con `node-version: ${{ matrix.node }}`; `run: npm ci`; `run: npm test`.

## Objective
Scrivere un workflow di GitHub Actions valido.

## Explanation
`on` elenca entrambi gli eventi con i filtri sui branch. La matrice crea un job per versione di Node, e `${{ matrix.node }}` passa il valore corrente a `setup-node`.

## Hints
1. `on:` ha bisogno sia di `push` sia di `pull_request`, ciascuno con `branches: [main]`.
2. Metti la matrice sotto `strategy: matrix: node: [20, 22]`.
3. Lo step di setup usa `with: node-version: ${{ matrix.node }}`.

## Test names
- Eventi di avvio
- Job con matrice
- Step
