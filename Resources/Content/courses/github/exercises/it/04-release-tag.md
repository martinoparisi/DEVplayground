---
id: gh-ex-release-tag
title: Tag per i rilasci
---
## Description
In un nuovo repository `lib` (branch `main`) fai tre commit — `Initial version`, `Fix bug`, `Add feature` — e crea tag **annotati** in modo che:

- `v1.0.0` punti a `Initial version` (messaggio `Release 1.0.0`);
- `v1.0.1` punti a `Fix bug` (messaggio `Release 1.0.1`);
- `v1.1.0` punti a `Add feature` (messaggio `Release 1.1.0`).

## Objective
Creare tag annotati sui commit giusti.

## Explanation
`git tag -a nome -m messaggio` crea un oggetto tag annotato che punta al commit corrente, quindi creare il tag subito dopo ogni commit segna con precisione ogni rilascio.

## Hints
1. Fai il commit, poi crea subito il tag con `git tag -a v1.0.0 -m "Release 1.0.0"`.
2. Ripeti per gli altri due commit.
3. Verifica con `git tag -n` o `git show v1.0.1`.

## Test names
- I tag puntano ai commit giusti
- Describe
