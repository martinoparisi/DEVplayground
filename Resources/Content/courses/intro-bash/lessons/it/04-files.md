## Lavorare con i file

Gli script spesso creano, esaminano e ripuliscono file. Qui ogni programma gira in una cartella usa e getta, quindi sperimenta liberamente: niente al di fuori può essere toccato.

```bash
mkdir -p project/src project/docs
echo 'print("hi")' > project/src/main.py      # > overwrites
echo "# Notes" > project/docs/README.md
echo "- first idea" >> project/docs/README.md # >> appends
ls -R project
wc -l project/docs/README.md
cp project/src/main.py project/src/backup.py
mv project/src/backup.py project/src/old.py
rm project/src/old.py
[ -f project/src/main.py ] && echo "main.py exists"
[ -d project/tmp ] || echo "no tmp directory"
```

Test comuni: `-f` file normale, `-d` directory, `-e` esiste, `-s` non vuoto, `-r`/`-w`/`-x` permessi.

## Leggere riga per riga

Il modo robusto per elaborare le righe — mantenendo intatti spazi e backslash — è `while IFS= read -r line`:

```bash
printf 'apple 3\npear 12\n\nfig 7\n' > stock.txt

total=0
while IFS= read -r line; do
    [ -z "$line" ] && continue              # skip blank lines
    name=${line% *}                         # remove the last " word"
    qty=${line##* }                         # keep only the last word
    total=$(( total + qty ))
    printf '%-6s %3d\n' "$name" "$qty"
done < stock.txt
echo "total $total"
```

Alimentare il ciclo con `< file` (invece di `cat file | while …`) lo tiene nella shell corrente, così variabili come `total` sopravvivono dopo il ciclo.

## find e here-document

`find` percorre gli alberi di directory; `-name` filtra con i glob, `-type f` tiene i file. Un **here-document** scrive testo su più righe senza acrobazie con echo:

```bash
mkdir -p site/css site/js
touch site/index.html site/css/main.css site/js/app.js site/js/util.js
find site -type f -name '*.js' | sort
echo "$(find site -type f | wc -l | tr -d ' ') files"

cat > site/config.ini <<EOF_CONFIG
[server]
port = 8080
name = demo
EOF_CONFIG
grep port site/config.ini
```

## Ripulire con trap

`trap 'comandi' EXIT` esegue del codice quando lo script termina, in qualunque modo termini — ideale per cancellare i file temporanei:

```bash
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"; echo "cleaned up"' EXIT
echo "data" > "$workdir/file.txt"
echo "working in a temp dir with $(ls "$workdir" | wc -l | tr -d ' ') file"
```

```quiz id=bash-files-q1 type=predict skill=bash-files lang=bash
? Che cosa stampa?
~~~
printf 'a\nb\nc\n' > list.txt
count=0
while IFS= read -r item; do
    count=$((count + 1))
done < list.txt
echo "$count $(wc -l < list.txt | tr -d ' ')"
~~~
= 3 3
> Il ciclo legge dal file nella shell corrente, quindi `count` mantiene il suo valore.
```

```quiz id=bash-files-q2 type=single skill=bash-files
? Quale comando aggiunge una riga a `log.txt` senza cancellarlo?
+ `echo "done" >> log.txt`
- `echo "done" > log.txt`
- `echo "done" | log.txt`
- `echo "done" < log.txt`
> `>>` aggiunge in fondo; `>` prima svuota il file.
```

```exercise
bash-ex-organize
```

> [!SUMMARY]
> - `>` scrive, `>>` aggiunge; verifica i file con `[ -f … ]`, `[ -d … ]`.
> - Leggi le righe con `while IFS= read -r line; do …; done < file`.
> - Usa `find` per cercare negli alberi, gli here-doc per il testo su più righe, `trap … EXIT` per ripulire.
