## Tutto è testo

Gli strumenti Unix leggono righe di testo e scrivono righe di testo, quindi si combinano con le pipe. Una manciata di essi copre quasi tutta l'elaborazione dei dati:

| Strumento | Fa |
|------|------|
| `grep pattern` | tiene le righe che corrispondono a uno schema (`-i` ignora maiuscole, `-v` inverte, `-c` conta, `-E` regex estese) |
| `cut -d, -f2` | sceglie i campi in base a un delimitatore |
| `sort` / `sort -n` / `sort -r` | ordina le righe (numericamente, al contrario) |
| `uniq -c` | conta le righe duplicate adiacenti (prima ordina!) |
| `tr 'a-z' 'A-Z'` | traduce o cancella caratteri |
| `sed 's/old/new/g'` | modifica le righe con sostituzioni |
| `awk '{ ... }'` | un piccolo linguaggio per colonne e aritmetica |
| `wc -l`, `head -n`, `tail -n` | conta, prime righe, ultime righe |

## grep e sed

```bash
log=$'INFO start\nERROR disk full\nINFO retry\nerror timeout\nWARN slow'

echo "$log" | grep -i error                 # case-insensitive match
echo "$log" | grep -vc INFO                 # count lines WITHOUT INFO
echo "$log" | grep -E '^(ERROR|WARN)'       # extended regex with alternation
echo "$log" | sed 's/INFO/info/'            # replace first match per line
echo "$log" | sed -E 's/^([A-Z]+) (.*)$/[\1] \2/' | head -n 2   # capture groups
```

`$'...'` permette di scrivere `\n` dentro una stringa. `sed -E` attiva le espressioni regolari estese, in cui `( )` catturano gruppi che `\1`, `\2` riutilizzano.

## awk: colonne e totali

`awk` divide ogni riga nei campi `$1`, `$2`, … (sugli spazi per default, o con `-F,` sulle virgole). Un programma è una lista di blocchi `schema { azione }`; `END` viene eseguito dopo l'ultima riga:

```bash
sales=$'Ada,book,12\nLinus,laptop,900\nAda,pen,3\nGrace,book,15'

echo "$sales" | awk -F, '{ total += $3 } END { print "total", total }'
echo "$sales" | awk -F, '$3 > 10 { print $1 " bought a " $2 }'
echo "$sales" | awk -F, '{ spent[$1] += $3 } END { for (n in spent) print n, spent[n] }' | sort
```

`spent[$1] += $3` usa un **array associativo** di awk; poiché awk percorre gli array senza un ordine preciso, l'output passa attraverso `sort`.

## La classica pipeline delle frequenze

Contare le cose è `sort | uniq -c | sort -rn`:

```bash
words="the cat and the hat and the bat"
echo "$words" | tr ' ' '\n' | sort | uniq -c | sort -rn | head -n 2
```

```quiz id=bash-text-q1 type=predict skill=bash-text lang=bash
? Che cosa stampa?
~~~
printf 'b 2\na 5\nc 1\na 1\n' | awk '{ sum[$1] += $2 } END { print sum["a"], sum["b"], sum["c"] }'
~~~
= 6 2 1
> awk somma la seconda colonna per ogni chiave della prima colonna.
```

```quiz id=bash-text-q2 type=single skill=bash-text
? Perché `uniq -c` di solito segue `sort`?
+ uniq unisce solo le righe duplicate *adiacenti*
- uniq richiede numeri
- sort toglie da solo i duplicati
> Senza ordinare, le righe uguali che non sono vicine vengono contate separatamente.
```

```exercise
bash-ex-log-report
```

> [!SUMMARY]
> - grep filtra, sed modifica, cut sceglie i campi, tr traduce i caratteri.
> - awk gestisce colonne, condizioni e totali; `END` viene eseguito dopo l'input.
> - `sort | uniq -c | sort -rn` è il conteggio delle frequenze standard.
