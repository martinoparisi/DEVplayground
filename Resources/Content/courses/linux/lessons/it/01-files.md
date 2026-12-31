## Un solo albero, che parte da /

Linux (e macOS) organizzano tutto in un unico albero di directory con radice in `/`. Alcune posizioni contano su ogni server:

| Percorso | Contiene |
|------|----------|
| `/etc` | configurazione di sistema |
| `/var/log` | log |
| `/home/<utente>` (`~`) | i file personali degli utenti |
| `/usr/bin`, `/usr/local/bin` | programmi |
| `/tmp` | file temporanei |
| `/srv`, `/opt` | servizi e software aggiuntivo |

Un percorso **assoluto** inizia con `/`; un percorso **relativo** parte dalla directory corrente. `.` è la directory corrente, `..` la sua genitrice, `~` la tua home.

## Muoversi e creare cose

```bash
pwd                                   # where am I? (a throwaway sandbox folder here)
mkdir -p project/src project/docs     # -p: create parents, no error if they exist
cd project
touch src/main.py docs/notes.md
echo "print('hi')" > src/main.py
ls -l src
cd docs && pwd | sed 's#.*/project#…/project#' && cd ..
cp src/main.py src/backup.py
mv src/backup.py src/old.py           # mv also renames
rm src/old.py
ls -R . | head -n 8
```

- `ls -l` formato lungo, `-a` include i file nascosti (nomi che iniziano con `.`), `-h` dimensioni leggibili.
- `cp -r` copia le directory; `rm -r` le cancella — **non c'è un cestino**, quindi ricontrolla prima di `rm -rf`.

## Leggere i file

```bash
printf 'line %s\n' 1 2 3 4 5 6 7 8 9 10 > numbers.txt
head -n 3 numbers.txt
tail -n 2 numbers.txt
wc -l numbers.txt
cat numbers.txt | grep -c line
du -sh numbers.txt | cut -f1
```

`less file` sfoglia i file lunghi (`/` per cercare, `q` per uscire); `tail -f log` segue un log mentre cresce.

> [!NOTE] Provalo in modo interattivo
> Questi esempi vengono eseguiti come script. Per esplorare con le mani apri la scheda **Playground › Code › Terminale**: una vera shell nella stessa sandbox, dentro la cartella del tuo spazio di lavoro.

```quiz id=lx-files-q1 type=single skill=lx-files
? Sei in `/var/www/app/src`. Quale percorso si riferisce a `/var/www/app/logs`?
+ `../logs`
- `./logs`
- `/logs`
- `~/logs`
> `..` risale a /var/www/app, poi entra in logs.
```

```quiz id=lx-files-q2 type=predict skill=lx-files lang=bash
? Che cosa stampa?
~~~
mkdir -p demo/a/b/c
cd demo/a/b
cd ../..
ls
~~~
= a
> Dopo essere sceso in demo/a/b ed essere risalito di due livelli sei in `demo`, che contiene solo `a`.
```

```exercise
lx-ex-organize
```

> [!SUMMARY]
> - Un solo albero da `/`; conosci `/etc`, `/var/log`, `~`, `/tmp`.
> - `pwd`, `cd`, `ls`, `mkdir -p`, `cp`, `mv`, `rm` (attenzione con `-r`).
> - `head`, `tail`, `wc`, `less`, `du` esaminano i file.
