## Functions

A shell function groups commands under a name. Arguments arrive as `$1`, `$2`, … (`$#` is their count, `"$@"` all of them). Use `local` so variables don't leak into the rest of the script. A function "returns" text by printing it, and a status code with `return`.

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

## Arguments and case

`case` matches a value against glob patterns — perfect for sub-commands and options:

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

`>&2` writes to standard error, where error messages belong. `$?` holds the status of the previous command.

## Fail fast

By default Bash keeps going after a failing command, which can turn a small error into a disaster (imagine `cd build` failing before `rm -rf *`). Professional scripts start with:

```bash error
set -euo pipefail

echo "step 1"
missing_variable_check="$UNDEFINED_THING"
echo "never printed"
```

- `-e` exits when a command fails, `-u` when an unset variable is used, `pipefail` makes a pipeline fail if any part fails.
- Handle expected failures explicitly: `command || fallback`, or `if command; then …`.

## Arrays (Bash 3.2 compatible)

Indexed arrays hold lists safely, even with spaces in elements:

```bash
files=("report 2024.txt" "notes.md" "data.csv")
files+=("extra.log")
echo "${#files[@]} files"
for f in "${files[@]}"; do
    echo "- $f (${f##*.})"               # ${var##*.} strips up to the last dot: the extension
done
```

```quiz id=bash-scripts-q1 type=predict skill=bash-scripts lang=bash
? What does this print?
~~~
count_args() { echo "$#"; }
items=("a b" "c")
count_args ${items[@]}
count_args "${items[@]}"
~~~
= 3
= 2
> Unquoted, "a b" is split into two words; quoted, each element stays one argument.
```

```quiz id=bash-scripts-q2 type=multiple skill=bash-scripts
? Which lines make a script stop on errors it didn't expect?
+ `set -e`
+ `set -o pipefail`
- `set -x`
+ `set -u`
> `-x` only prints each command before running it (tracing).
```

```exercise
bash-ex-calc
```

> [!SUMMARY]
> - Functions take `$1…`, use `local`, print results and `return` statuses.
> - `case` matches patterns; send errors to `>&2`.
> - Start scripts with `set -euo pipefail` and always quote `"${array[@]}"`.
