## I branch sono puntatori

Un **branch** è un'etichetta mobile che punta a un commit. Crearne uno è istantaneo e non costa nulla. Quando fai un commit, il branch corrente avanza al nuovo commit. I branch ti permettono di sviluppare una funzionalità o provare un'idea senza disturbare `main`.

```bash norun
git switch -c feature/search   # create and switch
git switch main                # back to main
git branch                     # list branches (* marks the current one)
git branch -d feature/search   # delete a merged branch
```

(`git checkout -b nome` è l'equivalente più vecchio di `git switch -c nome`.)

## Merge

Quando la funzionalità è pronta, uniscila in `main`:

```bash
set -e
git init -q -b main m && cd m
git config user.name L; git config user.email l@example.com
echo "home" > page.txt && git add . && git commit -q -m "Home page"

git switch -q -c feature
echo "search" >> page.txt && git commit -q -am "Add search"

git switch -q main
git merge -q feature
git log --oneline | cat
```

Poiché `main` non aveva nuovi commit da quando è partito `feature`, Git ha semplicemente spostato `main` in avanti — un merge **fast-forward**. Se entrambi i branch hanno nuovi commit, Git esegue un **merge a tre vie** usando l'antenato comune e crea un **commit di merge** con due genitori.

## Conflitti

Un conflitto si verifica quando entrambi i branch hanno cambiato le **stesse righe** di un file. Git si ferma e marca il file:

```text
<<<<<<< HEAD
color = red
=======
color = blue
>>>>>>> idea
```

La parte tra `<<<<<<<` e `=======` è il tuo branch; quella tra `=======` e `>>>>>>>` il branch in arrivo. Per risolvere:

1. Modifica il file fino al contenuto finale corretto e togli i marcatori.
2. Esegui `git add` sul file per segnarlo come risolto.
3. Esegui `git commit` per completare il merge (o `git merge --abort` per annullarlo).

```bash
set -e
git init -q -b main c && cd c
git config user.name L; git config user.email l@example.com
echo "color = gray" > settings.txt && git add . && git commit -q -m base
git switch -q -c idea && echo "color = blue" > settings.txt && git commit -q -am blue
git switch -q main && echo "color = red" > settings.txt && git commit -q -am red
git merge idea > /dev/null || echo "conflict!"
grep -c '^<<<<<<<' settings.txt
echo "color = purple" > settings.txt
git add settings.txt && git commit -q -m "Merge idea: purple"
git log --oneline | head -1 | cut -d' ' -f2-
```

Esercitati sullo stesso flusso in modo visivo nel **Git Lab** — missione «Risolvi un conflitto di merge».

> [!TIP] Tieni i branch di breve durata
> Più a lungo vive un branch, più diverge e più grandi diventano i conflitti. Unisci spesso piccole modifiche.

```quiz id=git-branch-q1 type=single skill=git-branch
? `main` non ha nuovi commit da quando `feature` si è separato. Che cosa fa `git merge feature` su main?
+ Porta `main` in fast-forward al commit di `feature`
- Crea un commit di merge con due genitori
- Segnala un conflitto
> Senza divergenza, Git sposta solo il puntatore.
```

```quiz id=git-branch-q2 type=single skill=git-branch
? Dopo aver sistemato i marcatori di conflitto in un file, che cosa dice a Git che il conflitto è risolto?
+ `git add file`
- Salvare il file
- `git status`
> Mettere il file in staging lo segna come risolto; poi un commit termina il merge.
```

```quiz id=git-branch-q3 type=truefalse skill=git-branch
? Creare un branch copia tutti i file del progetto.
= false
> Un branch è solo un puntatore a un commit; crearne uno è istantaneo.
```

```exercise
git-ex-branch-merge
```

> [!SUMMARY]
> - I branch sono puntatori economici; `git switch -c` ne crea uno.
> - I merge sono fast-forward (nessuna divergenza) o a tre vie (commit di merge).
> - Risolvi i conflitti modificando, poi `git add`, `git commit` — oppure `git merge --abort`.
