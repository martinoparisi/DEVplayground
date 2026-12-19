## find: cercare nell'albero

`find PERCORSO CONDIZIONI AZIONI` percorre un albero di directory e verifica ogni voce:

```bash
mkdir -p site/css site/js site/img logs
touch site/index.html site/css/main.css site/js/app.js site/js/vendor.min.js logs/app.log logs/old.log
echo "lots of data" > logs/big.log
find site -name '*.js' | sort                       # by name pattern (quote the glob!)
find . -type d -name 'c*' | sort                    # directories only
find logs -type f -size +0 | sort                   # non-empty files
find . -type f -name '*.log' ! -name 'app.log' | sort   # ! negates a test
```

Test comuni: `-name`/`-iname` (senza distinzione tra maiuscole e minuscole), `-type f|d|l`, `-size +10M`, `-mtime -7` (modificati negli ultimi 7 giorni), `-newer file`, `-path '*/node_modules/*' -prune`. Azioni: `-print` (predefinita), `-delete`, `-exec cmd {} +`.

## xargs: passare i risultati a un comando

`xargs` trasforma le righe dell'input in argomenti. Con `-print0`/`-0`, i nomi sono separati da byte NUL, quindi spazi e a capo nei nomi dei file sono sicuri:

```bash
mkdir -p docs
printf 'alpha\nbeta\n' > "docs/first note.txt"
printf 'gamma\n' > docs/second.txt
find docs -name '*.txt' -print0 | xargs -0 wc -l | sort
find docs -name '*.txt' -exec grep -l 'beta' {} +
```

## Archivi e checksum

`tar` raccoglie i file in un unico archivio (`c` crea, `x` estrae, `t` elenca, `z` gzip, `f` nome del file); i checksum verificano che un download o un backup sia integro:

```bash
mkdir -p data && printf 'id,value\n1,42\n' > data/report.csv && echo "notes" > data/readme.txt
tar -czf backup.tar.gz data
tar -tzf backup.tar.gz | sort
shasum -a 256 backup.tar.gz | cut -c1-16 | grep -c .
mkdir restore && tar -xzf backup.tar.gz -C restore
diff -r data restore/data && echo "restore identical"
```

> [!NOTE] BSD e GNU
> macOS ha le versioni BSD di questi strumenti; i server Linux hanno le versioni GNU. Le opzioni di tutti i giorni sono le stesse, ma alcune differiscono (`sha256sum` su Linux contro `shasum -a 256` su macOS, `sed -i ''` contro `sed -i`, `stat -c` contro `stat -f`).

```quiz id=lx-search-q1 type=single skill=lx-search
? Perché mettere tra virgolette lo schema in `find . -name '*.log'`?
+ Perché la shell non espanda da sola `*.log` prima che find lo veda
- Le virgolette rendono find insensibile a maiuscole e minuscole
- find richiede le virgolette attorno a ogni argomento
- Per cercare dentro i file
> Senza virgolette, la shell potrebbe sostituire *.log con i nomi corrispondenti nella cartella corrente.
```

```quiz id=lx-search-q2 type=single skill=lx-search
? Quale comando elenca il contenuto di `site.tar.gz` senza estrarlo?
+ `tar -tzf site.tar.gz`
- `tar -xzf site.tar.gz`
- `tar -czf site.tar.gz`
- `cat site.tar.gz`
> t = elenca, z = gzip, f = il file dell'archivio.
```

```exercise
lx-ex-cleanup
```

> [!SUMMARY]
> - `find` cerca per nome, tipo, dimensione e data, e può fare `-delete` o `-exec`.
> - `-print0 | xargs -0` gestisce in sicurezza qualsiasi nome di file.
> - `tar -czf/-tzf/-xzf` crea, elenca ed estrae archivi; i checksum verificano l'integrità.
