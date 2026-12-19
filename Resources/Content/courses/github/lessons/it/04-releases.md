## I tag segnano le versioni

Un **tag** è un puntatore con un nome a un commit che non si sposta mai — perfetto per le versioni. Usa i tag **annotati** per i rilasci (memorizzano autore, data e messaggio) e il **versionamento semantico**: `MAJOR.MINOR.PATCH` (modifica incompatibile . nuova funzionalità . correzione di bug).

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

Su GitHub una **release** viene creata a partire da un tag, con delle note (spesso generate dalle PR unite) e allegati scaricabili come i binari.

## Funzioni di collaborazione

- **Issue**: segnalazioni di bug e attività, con etichette, assegnatari e milestone. Una descrizione di PR che contiene `Fixes #42` chiude l'issue 42 quando viene unita.
- **Fork**: la tua copia del repository di qualcun altro; fai push sul fork e apri una PR verso l'originale («upstream»).
- **Protezione dei branch / ruleset**: richiedi revisioni e controlli superati prima del merge in `main`, vieta i force push.
- **CODEOWNERS**: richiede automaticamente la revisione ai responsabili dei file che una PR tocca.
- **Modelli**: `.github/ISSUE_TEMPLATE/` e `.github/pull_request_template.md` standardizzano ciò che le persone scrivono.

## La riga di comando gh

La CLI ufficiale `gh` fa tutto questo dal terminale (richiede accesso alla rete e un login, quindi provala sulla tua macchina):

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
? Un rilascio aggiunge una nuova funzionalità senza rompere gli utenti esistenti. Versione attuale 2.4.1. Prossima versione?
+ 2.5.0
- 3.0.0
- 2.4.2
- 2.4.1.1
> Le nuove funzionalità retrocompatibili aumentano MINOR e azzerano PATCH.
```

```quiz id=gh-rel-q2 type=truefalse skill=gh-releases
? `git push` invia automaticamente i tuoi tag al remote.
= false
> Pubblica i tag in modo esplicito (`git push origin v1.0.0`) o con `--follow-tags`.
```

```exercise
gh-ex-release-tag
```

> [!SUMMARY]
> - Tag annotati + versionamento semantico segnano i rilasci; pubblicali in modo esplicito.
> - Issue, fork, protezione dei branch, CODEOWNERS e modelli organizzano la collaborazione.
> - La CLI `gh` automatizza repository, PR, controlli e rilasci.
