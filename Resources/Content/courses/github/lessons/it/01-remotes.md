## Git è distribuito, GitHub è un punto d'incontro

Ogni clone di un repository Git è completo: tutta la storia, tutti i branch. GitHub ospita una copia che tutti concordano di condividere — il **remote**, chiamato per convenzione `origin`. Lavori in locale, poi fai **push** dei tuoi commit verso il remote e **pull** dei commit degli altri da esso.

Qui il lato «GitHub» è un **repository bare** locale (un repository senza cartella di lavoro, esattamente ciò che memorizzano i server). I comandi Git sono gli stessi che useresti con gli URL `https://github.com/...`:

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"
git config --global init.defaultBranch main

git init -q --bare github.git                     # plays the role of the GitHub repository

git clone -q github.git ada && cd ada              # Ada clones it
echo "# Shop" > README.md
git add README.md && git commit -q -m "Add README"
git push -q -u origin main                        # -u: remember origin/main as upstream
cd ..

git clone -q github.git linus && cd linus          # Linus clones the same repository
git log --oneline | cat
echo "Shipping: 2 days" >> README.md
git commit -q -am "Document shipping"
git push -q
cd ../ada
git pull -q                                       # Ada receives Linus' commit
git log --format='%s (%an)' | cat
```

## I comandi di tutti i giorni

| Comando | Fa |
|---------|------|
| `git clone URL` | copia un repository e imposta `origin` |
| `git remote -v` | elenca i remote e i loro URL |
| `git fetch` | scarica i nuovi commit, non tocca i tuoi file |
| `git pull` | fetch + integrazione nel branch corrente |
| `git push` | carica i tuoi commit sul remote |
| `git status -sb` | mostra «ahead 2» / «behind 1» rispetto all'upstream |

## Quando le storie divergono

Se qualcuno ha fatto push mentre tu facevi commit, `git push` viene **rifiutato**: il remote ha commit che tu non hai. Prima fai pull (unendo o facendo rebase del tuo lavoro sopra), poi push. `git pull --rebase` riapplica i tuoi commit locali sopra quelli remoti e mantiene lineare la storia:

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q --bare hub.git
git clone -q hub.git a && (cd a && echo 1 > a.txt && git add . && git commit -qm "A1" && git push -q -u origin main)
git clone -q hub.git b
(cd a && echo 2 >> a.txt && git commit -qam "A2" && git push -q)
cd b
echo "b" > b.txt && git add . && git commit -qm "B1"
git push -q 2>/dev/null || echo "push rejected: the remote has new commits"
git pull -q --rebase
git push -q
git log --format=%s | cat
```

```quiz id=gh-remote-q1 type=single skill=gh-remotes
? Il tuo push viene rifiutato perché il remote ha commit che tu non hai. Che cosa fai?
+ Fai pull (merge o rebase) delle modifiche remote, poi di nuovo push
- Fai push con --force per sovrascrivere il remote
- Cancelli il repository locale
- Aspetti: GitHub unisce automaticamente
> Prima integra; un force-push cancellerebbe il lavoro degli altri.
```

```quiz id=gh-remote-q2 type=single skill=gh-remotes
? Qual è la differenza tra `git fetch` e `git pull`?
+ fetch scarica soltanto; pull scarica e integra nel tuo branch
- fetch carica, pull scarica
- Sono identici
- pull funziona solo su GitHub
> pull = fetch + merge (o rebase).
```

```exercise
gh-ex-push-pull
```

> [!SUMMARY]
> - `origin` è il remote condiviso; `clone`, `fetch`, `pull`, `push` si sincronizzano con esso.
> - `push -u` imposta l'upstream; `status -sb` mostra ahead/behind.
> - Push rifiutato → pull (preferibilmente `--rebase`) → push. Mai force-push sui branch condivisi.
