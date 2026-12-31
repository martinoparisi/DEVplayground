## Branch di funzionalità

I team mantengono `main` sempre pronto per il rilascio. Ogni modifica avviene sul proprio **branch di funzionalità**, viene pubblicata con push e proposta come **pull request** (PR): una pagina su GitHub che mostra il diff, dove i colleghi revisionano, la CI esegue i test e alla fine la modifica viene unita.

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q --bare hub.git
git clone -q hub.git app && cd app
echo "v1" > app.txt && git add . && git commit -qm "Initial version" && git push -q -u origin main

git switch -q -c feature/search                     # 1. branch from main
echo "search box" > search.txt && git add . && git commit -qm "Add search box"
echo "search results" >> search.txt && git commit -qam "Show search results"
git push -q -u origin feature/search                 # 2. push the branch → open a PR on GitHub

git switch -q main                                   # 3. after approval: merge
git merge -q --no-ff -m "Merge pull request #1 from feature/search" feature/search
git push -q
git log --graph --format=%s | cat
git branch -d feature/search >/dev/null && git push -q origin --delete feature/search
git branch -a | cat
```

## Strategie di merge

GitHub offre tre pulsanti, e di solito i team ne scelgono uno:

| Strategia | Storia su main | Adatta per |
|----------|----------------|----------|
| **Merge commit** | tutti i commit del branch + un commit di merge | conservare la storia esatta |
| **Squash and merge** | un commit per PR | un main pulito e leggibile |
| **Rebase and merge** | i commit del branch riapplicati in modo lineare | storia lineare con i singoli commit |

```bash
set -e
git config --global user.name "Ada"; git config --global user.email "ada@example.com"; git config --global init.defaultBranch main
git init -q repo && cd repo
echo base > f.txt && git add . && git commit -qm "Base"
git switch -q -c fix/typos
echo "a" >> f.txt && git commit -qam "Fix typo 1"
echo "b" >> f.txt && git commit -qam "Fix typo 2"
git switch -q main
git merge -q --squash fix/typos && git commit -qm "Fix typos (#2)"
git log --format=%s | cat
```

## Revisionare

Le buone PR sono piccole, mirate e spiegano il *perché*. I revisori commentano le righe, chiedono modifiche o approvano; le regole di protezione dei branch possono richiedere approvazioni e controlli superati prima del merge. Tieni aggiornato il tuo branch con `git pull --rebase origin main` (o unendo main al suo interno) per risolvere i conflitti prima del merge.

```quiz id=gh-pr-q1 type=single skill=gh-prs
? Una PR ha 14 piccoli commit «wip». Il team vuole su main un commit ordinato per funzionalità. Quale opzione di merge?
+ Squash and merge
- Create a merge commit
- Rebase and merge
- Force-push di main
> Squash riduce la PR a un unico commit.
```

```quiz id=gh-pr-q2 type=multiple skill=gh-prs
? Che cosa rende una pull request facile da revisionare?
+ Una modifica piccola e mirata
+ Una descrizione che spiega perché la modifica serve
+ Controlli automatici superati
- Mescolare un refactoring, una nuova funzionalità e modifiche di formattazione
> Modifiche non collegate in una sola PR nascondono le parti importanti.
```

```exercise
gh-ex-feature-branch
```

> [!SUMMARY]
> - Lavora su branch di funzionalità, pubblicali e apri pull request per la revisione.
> - Merge commit, squash o rebase — scegli una convenzione per repository.
> - Tieni piccole le PR, spiega il perché, e lascia che CI e revisori decidano il merge.
