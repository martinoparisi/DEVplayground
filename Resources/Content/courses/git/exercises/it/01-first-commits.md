---
id: git-ex-first-commits
title: Primi commit con Git vero
---
## Description
Scrivi uno script Bash che usa **Git vero** (in una cartella temporanea nella sandbox) per:

1. creare un repository in una nuova cartella `project` con il branch `main` ed entrarci;
2. impostare nome ed email dell'utente (valori qualsiasi);
3. creare `README.md` con il contenuto `# Project` e farne il commit con il messaggio `Add README`;
4. creare `notes.txt` con il contenuto `first note` e farne il commit con il messaggio `Add notes`.

I test poi esaminano il tuo repository.

## Objective
Eseguire il ciclo init → add → commit dalla riga di comando.

## Explanation
`git init -b main` dà il nome al primo branch. Ogni file viene messo in staging con `git add` e registrato con `git commit -m`. L'identità del repository va configurata prima di fare commit.

## Hints
1. `git init -q -b main project` poi `cd project`.
2. Configura l'identità con `git config user.name "..."` e `git config user.email "..."`.
3. Per ogni file: scrivilo con `echo ... > file`, `git add file`, `git commit -q -m "messaggio"`.

## Test names
- Due commit con i messaggi giusti
- Directory di lavoro pulita
- Contenuto del README
