## Funzioni

Una funzione di shell raggruppa dei comandi sotto un nome. Gli argomenti arrivano come `$1`, `$2`, … (`$#` è il loro numero, `"$@"` tutti quanti). Usa `local` perché le variabili non finiscano nel resto dello script. Una funzione «restituisce» testo stampandolo, e un codice di stato con `return`.

```bash
greet() {
    local name="${1:-stranger}"          # default value if $1 is empty
    echo "Hello, $name!"
}

is_even() {
    (( $1 % 2 == 0 ))                    # arithmetic test: status 0 when true
}

greet Ada
greet
for n in 3 8; do
    if is_even "$n"; then echo "$n is even"; else echo "$n is odd"; fi
done
upper=$(greet linus | tr '[:lower:]' '[:upper:]')   # capture output
echo "$upper"
```

## Argomenti e case

`case` confronta un valore con degli schemi glob — perfetto per sottocomandi e opzioni:

```bash
run() {
    case "$1" in
        start|run) echo "starting ${2:-app}" ;;
        stop)      echo "stopping" ;;
        -h|--help) echo "usage: run start|stop [name]" ;;
        *)         echo "unknown command: $1" >&2; return 2 ;;
    esac
}

run start api
run stop
run --help
run explode || echo "exit status $?"
```

`>&2` scrive sullo standard error, dove vanno i messaggi d'errore. `$?` contiene lo stato del comando precedente.

## Fallire subito

Per default Bash continua dopo un comando fallito, il che può trasformare un piccolo errore in un disastro (immagina `cd build` che fallisce prima di `rm -rf *`). Gli script professionali iniziano con:

```bash error
set -euo pipefail

echo "step 1"
missing_variable_check="$UNDEFINED_THING"
echo "never printed"
```

- `-e` esce quando un comando fallisce, `-u` quando si usa una variabile non impostata, `pipefail` fa fallire una pipeline se fallisce una qualsiasi sua parte.
- Gestisci esplicitamente i fallimenti previsti: `comando || alternativa`, oppure `if comando; then …`.

## Array (compatibili con Bash 3.2)

Gli array indicizzati contengono liste in modo sicuro, anche con spazi negli elementi:

```bash
files=("report 2024.txt" "notes.md" "data.csv")
files+=("extra.log")
echo "${#files[@]} files"
for f in "${files[@]}"; do
    echo "- $f (${f##*.})"               # ${var##*.} strips up to the last dot: the extension
done
```

```quiz id=bash-scripts-q1 type=predict skill=bash-scripts lang=bash
? Che cosa stampa?
~~~
count_args() { echo "$#"; }
items=("a b" "c")
count_args ${items[@]}
count_args "${items[@]}"
~~~
= 3
= 2
> Senza virgolette, "a b" viene diviso in due parole; con le virgolette, ogni elemento resta un solo argomento.
```

```quiz id=bash-scripts-q2 type=multiple skill=bash-scripts
? Quali righe fanno fermare uno script sugli errori che non si aspettava?
+ `set -e`
+ `set -o pipefail`
- `set -x`
+ `set -u`
> `-x` si limita a stampare ogni comando prima di eseguirlo (tracciamento).
```

```exercise
bash-ex-calc
```

> [!SUMMARY]
> - Le funzioni ricevono `$1…`, usano `local`, stampano i risultati e restituiscono stati con `return`.
> - `case` confronta schemi; manda gli errori su `>&2`.
> - Inizia gli script con `set -euo pipefail` e metti sempre tra virgolette `"${array[@]}"`.
