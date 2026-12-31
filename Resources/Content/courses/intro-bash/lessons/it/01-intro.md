## Comandi e variabili

Uno script di shell è una sequenza di comandi, esattamente come li scriveresti nel Terminale. Le variabili si assegnano **senza spazi** attorno a `=` e si leggono con `$`:

```bash
name="Dev Playground"
count=3
echo "Hello from $name"
echo "Next: $((count + 1))"
today=$(date +%Y)
echo "Year: $today"
```

`$((...))` fa aritmetica intera; `$(comando)` cattura l'output di un comando (*sostituzione di comando*).

> [!MISTAKE] Spazi attorno a =
> `count = 3` esegue un comando chiamato `count` con gli argomenti `=` e `3`. Le assegnazioni non hanno spazi.

## Metti le variabili tra virgolette

Le variabili senza virgolette vengono divise sugli spazi ed espanse come glob. Le virgolette mantengono intatto un valore:

```bash
file="my notes.txt"
touch "$file"
ls -1
for word in $file; do echo "unquoted piece: $word"; done
for word in "$file"; do echo "quoted: $word"; done
```

La regola pratica: scrivi **sempre** `"$var"`, a meno che tu non voglia proprio la divisione. Gli apici singoli `'…'` disattivano ogni espansione; le virgolette doppie `"…"` permettono `$var` e `$(…)`.

## Codici di uscita e condizioni

Ogni comando restituisce un **codice di uscita**: `0` significa successo, qualsiasi altro valore fallimento. `if` esegue un comando e ne controlla il codice di uscita; `[[ ... ]]` è un comando per i test:

```bash
n=7
if [[ $n -gt 5 ]]; then
  echo "$n is greater than 5"
fi

if grep -q "error" <<< "no problems here"; then
  echo "found an error"
else
  echo "clean (grep exit code was $?)"
fi
```

I confronti numerici usano `-eq -ne -lt -le -gt -ge`; quelli tra stringhe `==`, `!=`, `-z` (vuota).

```quiz id=bash-intro-q1 type=predict skill=bash-basics lang=bash
? Che cosa stampa?
~~~
a=5
b="5"
if [[ $a -eq $b ]]; then echo same; else echo different; fi
echo $((a * 2 + 1))
~~~
= same
= 11
> Le variabili di shell sono stringhe; `-eq` le confronta come interi.
```

## Cicli e pipe

Una **pipe** `|` manda l'output di un comando all'input del successivo. Piccoli strumenti combinati così rispondono a domande sorprendentemente complesse:

```bash
printf 'apple\nbanana\napple\ncherry\napple\n' > fruits.txt
sort fruits.txt | uniq -c | sort -rn | head -n 1
for f in apple cherry; do
  echo "$f: $(grep -c "^$f$" fruits.txt)"
done
```

`sort | uniq -c | sort -rn` conta e ordina le righe — la classica pipeline «primi N» della shell.

> [!TIP] Script più sicuri
> Inizia gli script con `set -euo pipefail`: si fermano in caso di errore (`-e`), di variabili non impostate (`-u`) e quando fallisce un qualsiasi comando di una pipeline. Controlla gli script con ShellCheck.

```quiz id=bash-intro-q2 type=single skill=bash-basics
? Quale codice di uscita significa successo?
+ 0
- 1
- -1
- Qualsiasi valore diverso da zero
> Zero è successo; i codici diversi da zero descrivono i fallimenti.
```

```quiz id=bash-intro-q3 type=single skill=bash-basics
? `msg='Total: $count'` — che cosa stampa `echo "$msg"`?
+ `Total: $count` alla lettera
- `Total:` seguito dal valore di count
> Gli apici singoli impediscono l'espansione quando la stringa viene creata.
```

```exercise
bash-ex-word-stats
```

> [!SUMMARY]
> - `var=valore` (senza spazi), si legge con `"$var"`; `$((…))` per i calcoli, `$(…)` per l'output di un comando.
> - Metti sempre le espansioni tra virgolette.
> - Codice di uscita 0 = successo; `if`, `[[ … ]]`, `&&`, `||` si diramano in base a esso.
> - Le pipe combinano piccoli strumenti; `set -euo pipefail` fa fallire subito gli script.
