## In quale situazione sei?

Come annullare dipende da **dove** si trova la modifica indesiderata:

| Situazione | Comando | Effetto |
|-----------|---------|--------|
| File modificato, non in staging, lo rivuoi com'era | `git restore file` | File di lavoro ← versione in staging/confermata |
| Messo in staging per errore | `git restore --staged file` | Toglie dallo staging; le modifiche restano nel file |
| Messaggio dell'ultimo commit sbagliato (non pubblicato) | `git commit --amend -m "…"` | Sostituisce l'ultimo commit |
| Un commit sbagliato, già condiviso | `git revert <hash>` | Nuovo commit che lo inverte |
| Buttare via commit locali (non condivisi) | `git reset --hard <hash>` | Riporta indietro il branch; **scarta** il lavoro |

```bash
set -e
git init -q -b main u && cd u
git config user.name L; git config user.email l@example.com
echo "v1" > app.txt && git add app.txt && git commit -q -m "v1"

echo "oops" > app.txt
git restore app.txt
cat app.txt

echo "v2" > app.txt && git commit -q -am "v2"
git revert --no-edit HEAD > /dev/null
cat app.txt
git log --oneline | wc -l | tr -d ' '
```

`git revert HEAD` ha creato un **terzo** commit che annulla «v2», quindi il file torna a `v1` e la storia mostra comunque cosa è successo.

## revert contro reset

- **revert** aggiunge storia. Sicuro sui branch condivisi: la copia di nessuno si rompe.
- **reset** riscrive la storia spostando il puntatore del branch. Va bene per i commit locali che nessun altro ha; è dannoso per quelli già pubblicati, perché le storie dei colleghi non corrispondono più.

> [!WARNING] Comandi distruttivi
> `git reset --hard`, `git checkout -- file`, `git restore file` e `git clean -fd` scartano **per sempre** il lavoro non confermato. Git non può recuperare modifiche che non sono mai state in un commit. Nel dubbio, prima `git stash` — mette da parte le tue modifiche.

## La rete di sicurezza: reflog

Git tiene un registro di dove è stato `HEAD` (`git reflog`). I commit «spariti» dopo un reset di solito sono ancora raggiungibili da lì per un po':

```bash norun
git reflog                  # find the hash before the mistake
git reset --hard HEAD@{2}   # go back to it
```

## Ignorare file

Un file `.gitignore` elenca gli schemi che Git non deve mai tracciare: output di build, dipendenze, file dell'editor — e **segreti**:

```text
node_modules/
build/
*.log
.env
```

```quiz id=git-undo-q1 type=single skill=git-undo
? Un commit sbagliato è già sul branch condiviso `main`. Come lo annulli?
+ `git revert <hash>`
- `git reset --hard HEAD~1` e push
- Cancelli il repository
> Revert aggiunge un commit inverso senza riscrivere la storia condivisa.
```

```quiz id=git-undo-q2 type=single skill=git-undo
? Hai eseguito per errore `git add config.json` ma vuoi tenere le modifiche. Quale comando?
+ `git restore --staged config.json`
- `git restore config.json`
- `git reset --hard`
> `--staged` toglie solo dallo staging; `restore` semplice scarterebbe le modifiche.
```

```quiz id=git-undo-q3 type=multiple skill=git-undo
? Quali comandi possono far perdere per sempre modifiche non confermate? Seleziona tutte le risposte corrette.
+ `git reset --hard`
+ `git restore file.txt`
+ `git clean -fd`
- `git status`
> Fai un commit o uno stash prima di eseguirli.
```

```exercise
git-ex-undo
```

> [!SUMMARY]
> - `restore` per i file, `restore --staged` per togliere dallo staging, `--amend` per l'ultimo commit locale.
> - `revert` per la storia condivisa; `reset` solo per commit locali non condivisi.
> - Il lavoro non confermato cancellato da `reset --hard`/`restore`/`clean` è perso; `reflog` salva solo i commit.
> - `.gitignore` tiene fuori i file generati e i segreti.
