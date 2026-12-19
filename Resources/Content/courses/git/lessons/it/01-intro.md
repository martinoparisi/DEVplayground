## Il problema

Senza controllo di versione, i progetti accumulano file come `relazione_finale.docx`, `relazione_finale_v2_VERA.docx`. Nessuno sa cosa è cambiato, quando o perché — e tornare alla «versione che ieri funzionava» è un tirare a indovinare. **Git** registra la storia di un progetto come una serie di **istantanee**, così puoi vedere ogni modifica, tornare a qualsiasi punto e lavorare in parallelo con altri senza sovrascrivervi a vicenda.

## Istantanee, non differenze

Ogni **commit** è un'istantanea di tutti i file tracciati in un certo momento, più dei metadati: autore, data, messaggio e un puntatore al commit **genitore**. I commit sono identificati da un hash come `a1b2c3d`. Seguendo all'indietro i puntatori ai genitori si ottiene la storia del progetto.

```text
a1b2c3d  Add README          ← first commit (no parent)
   ↑
e4f5a6b  Add login page      ← parent: a1b2c3d
   ↑
9c8d7e6  Fix password check  ← parent: e4f5a6b   (HEAD → main)
```

`HEAD` è «dove ti trovi adesso» — di solito l'ultimo commit del branch corrente.

## Le tre aree

Git separa **ciò che stai modificando** da **ciò che farai entrare nel commit**:

| Area | Cosa contiene | Avanza con |
|------|---------------|--------------------|
| Directory di lavoro | I tuoi file così come sono sul disco | Le modifiche |
| Staging area (indice) | Il contenuto esatto del prossimo commit | `git add` |
| Repository | Le istantanee confermate | `git commit` |

La staging area ti permette di fare il commit di *una parte* del lavoro: correggi due bug non collegati, poi prepara e conferma ogni correzione separatamente, così la storia resta comprensibile.

```bash norun
git status        # what changed, what's staged
git add app.py    # stage this file's current content
git commit -m "Fix rounding of totals"
```

## Leggere git status

`git status` è il comando che userai più spesso. I file possono essere:

- **untracked** — nuovi, Git non li segue ancora;
- **modified** — cambiati dall'ultimo commit, non in staging;
- **staged** — saranno nel prossimo commit;
- **clean** — identici all'ultimo commit.

Provalo nel **Git Lab** (Playground › Git Lab): esegui `git init`, crea un file con `echo "hi" > notes.txt` e guardalo passare dalla directory di lavoro alla staging area e poi nel repository mentre esegui `git add` e `git commit`. I pannelli in basso mostrano le tre aree in tempo reale.

```quiz id=git-intro-q1 type=single skill=git-model
? Hai modificato `a.py` e `b.py` ma vuoi fare il commit solo della modifica ad `a.py`. Che cosa fai?
+ `git add a.py`, poi `git commit`
- `git commit a.py b.py`, poi annulli `b.py`
- Prima copi `b.py` da un'altra parte
> La staging area esiste proprio per scegliere cosa entra nel prossimo commit.
```

```quiz id=git-intro-q2 type=multiple skill=git-model
? Che cosa contiene un commit? Seleziona tutte le risposte corrette.
+ Un'istantanea dei file tracciati
+ Un messaggio, un autore e una data
+ Un riferimento ai suoi commit genitori
- Una copia della staging area di ogni altro branch
> I commit sono istantanee con metadati, collegate in un grafo della storia.
```

```quiz id=git-intro-q3 type=truefalse skill=git-model
? Un file appena creato viene incluso automaticamente nel prossimo commit.
= false
> I file nuovi restano untracked finché non li aggiungi con `git add`.
```

> [!SUMMARY]
> - Git memorizza la storia come istantanee collegate (commit); `HEAD` indica dove ti trovi.
> - Directory di lavoro → `git add` → staging area → `git commit` → repository.
> - `git status` ti dice in quale area si trova ogni modifica.
