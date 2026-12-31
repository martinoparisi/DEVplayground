## Un primo repository

Questo esempio esegue **Git vero** dentro la sandbox, in una cartella temporanea che viene cancellata alla fine. Premi **Provalo**:

```bash
set -e
git init -q -b main demo && cd demo
git config user.name "Learner"
git config user.email "learner@example.com"

echo "# Shopping list" > README.md
git status --short
git add README.md
git commit -q -m "Add README"

echo "- milk" >> README.md
git status --short
git commit -q -am "Add milk"
git log --oneline | wc -l | tr -d ' '
```

`git status --short` stampa `??` per i file untracked e ` M` per quelli modificati. `git commit -am` mette in staging ogni file **tracciato** modificato e fa il commit in un solo passo (non aggiunge i file nuovi, untracked).

> [!NOTE] Identità
> Ogni commit registra un autore. Sul tuo computer lo imposti una volta con `git config --global user.name "Il tuo nome"` e `git config --global user.email tu@example.com`.

## Buoni commit

Un commit dovrebbe essere **una modifica logica** con un messaggio che la spiega. Convenzioni che funzionano bene:

- Riga di riepilogo all'imperativo, circa 50 caratteri: *«Add search to product list»*, non *«added stuff»*.
- Se serve, una riga vuota e un corpo che spiega il **perché**, non il come — il come lo mostra già il diff.
- Fai commit spesso, ma non fare commit di codice rotto sui branch condivisi.

Molti team usano i **Conventional Commits**: `feat: add search`, `fix: handle empty cart`, `docs: explain setup`.

## Leggere la storia

```bash norun
git log                    # full history, newest first
git log --oneline --graph  # compact, with branch graph
git show a1b2c3d           # one commit: message and diff
git diff                   # working directory vs staging area
git diff --staged          # staging area vs last commit
git blame app.py           # who last changed each line
```

L'output di `git diff` marca le righe rimosse con `-` e quelle aggiunte con `+`.

```bash
set -e
git init -q -b main d && cd d
git config user.name L; git config user.email l@example.com
printf 'apples\npears\n' > list.txt
git add list.txt && git commit -q -m "Start list"
printf 'apples\nplums\n' > list.txt
git diff | tail -n 3
```

```quiz id=git-commit-q1 type=single skill=git-commit
? Qual è il messaggio di commit migliore?
- `changes`
- `fixed it`
+ `Fix total when the cart is empty`
- `Update app.py, cart.py and tests`
> All'imperativo, specifico e sul *cosa/perché* della modifica.
```

```quiz id=git-commit-q2 type=single skill=git-commit
? Dopo aver modificato di nuovo un file già in staging, che cosa mostra `git diff --staged`?
+ Solo le modifiche in staging
- Tutte le modifiche, comprese le ultime
- Niente
> `--staged` confronta la staging area con l'ultimo commit; `git diff` mostra le modifiche non in staging.
```

```quiz id=git-commit-q3 type=truefalse skill=git-commit
? `git commit -am "msg"` fa il commit anche dei file nuovi untracked.
= false
> `-a` mette in staging solo i file tracciati modificati o cancellati; i file nuovi richiedono `git add`.
```

```exercise
git-ex-first-commits
```

> [!SUMMARY]
> - `git init`, `git add`, `git commit -m` creano la storia; `-am` conferma le modifiche ai file tracciati.
> - Una modifica logica per commit, riga di riepilogo all'imperativo.
> - Esamina con `git log --oneline`, `git show`, `git diff [--staged]`.
