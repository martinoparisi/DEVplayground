## Remote

Un **remote** è un'altra copia del repository, di solito su un server come GitHub, GitLab o un server aziendale. Il tuo repository locale e il remote si scambiano i commit in modo esplicito — niente si sincronizza da solo.

```bash norun
git clone https://github.com/user/project.git   # copy a repository (remote named "origin")
git remote -v                                   # list remotes
git fetch                                       # download new commits, don't change your branches
git pull                                        # fetch + merge into the current branch
git push                                        # upload your commits
git push -u origin feature/search               # first push of a new branch
```

`origin/main` è un **branch di tracciamento remoto**: la tua registrazione locale di dove si trovava `main` sul remote all'ultimo fetch.

> [!NOTE] Perché un push può essere rifiutato
> Se qualcuno ha pubblicato commit che tu non hai, il tuo push viene rifiutato (non fast-forward). Prima `git pull`, risolvi eventuali conflitti, poi push. Non «risolvere» mai il problema con `git push --force` su un branch condiviso.

## Il flusso delle pull request

La maggior parte dei team non fa mai commit direttamente su `main`:

1. Crea un branch: `git switch -c fix/empty-cart`.
2. Fai commit di modifiche mirate; pubblica il branch con push.
3. Apri una **pull request** (merge request) sul servizio di hosting.
4. Partono i test automatici (CI); i colleghi **revisionano** il diff e commentano.
5. Rispondi ai commenti con altri commit; quando è approvata, fai il merge.

Le pull request trasformano ogni modifica in un'unità revisionata, testata e documentata — anche nei progetti personali, aprire una PR verso te stesso è una buona abitudine.

## Tieni fuori i segreti

Tutto ciò che viene confermato e pubblicato va considerato pubblico e permanente: cancellarlo in un commit successivo lo lascia nella storia. Non fare mai commit di chiavi API, password, file `.env` o chiavi private. Mettili nel `.gitignore` e usa variabili d'ambiente o un gestore di segreti. Se un segreto viene pubblicato, **ruotalo subito** — toglierlo dalla storia non basta.

```quiz id=git-remote-q1 type=single skill=git-remote
? Qual è la differenza tra `git fetch` e `git pull`?
+ `fetch` scarica soltanto; `pull` scarica e unisce nel branch corrente
- Sono identici
- `fetch` carica, `pull` scarica
> `pull` = `fetch` + merge (o rebase).
```

```quiz id=git-remote-q2 type=single skill=git-remote
? Hai pubblicato per errore una chiave API. Qual è l'azione più importante?
+ Revocare/ruotare subito la chiave
- Cancellare il file in un nuovo commit
- Rendere privato il repository
> La storia e i fork potrebbero già contenerla; solo la rotazione rende inutile la chiave trapelata.
```

```quiz id=git-remote-q3 type=multiple skill=git-remote
? Che cosa succede in una tipica pull request? Seleziona tutte le risposte corrette.
+ I colleghi revisionano le modifiche
+ Sul branch partono i test automatici
- Il branch viene unito senza revisione
+ Si risponde ai commenti con nuovi commit
> Revisione e CI prima del merge sono lo scopo delle PR.
```

```exercise
git-ex-ignore
```

> [!SUMMARY]
> - I remote sono altre copie; `clone`, `fetch`, `pull`, `push` spostano i commit tra di loro.
> - Lavora sui branch e unisci tramite pull request revisionate.
> - Non fare mai commit di segreti; ignorali e ruota quelli che trapelano.
