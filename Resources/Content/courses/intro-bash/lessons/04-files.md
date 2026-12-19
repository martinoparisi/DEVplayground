## Working with files

Scripts often create, inspect and clean up files. Here every program runs in a throwaway folder, so experiment freely: nothing outside it can be touched.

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

Common tests: `-f` regular file, `-d` directory, `-e` exists, `-s` not empty, `-r`/`-w`/`-x` permissions.

## Reading line by line

The robust way to process lines — keeping spaces and backslashes intact — is `while IFS= read -r line`:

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

Feeding the loop with `< file` (instead of `cat file | while …`) keeps it in the current shell, so variables like `total` survive after the loop.

## find and here-documents

`find` walks directory trees; `-name` filters with globs, `-type f` keeps files. A **here-document** writes multi-line text without echo gymnastics:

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

## Cleaning up with trap

`trap 'commands' EXIT` runs code when the script ends, however it ends — ideal for deleting temporary files:

```bash
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"; echo "cleaned up"' EXIT
echo "data" > "$workdir/file.txt"
echo "working in a temp dir with $(ls "$workdir" | wc -l | tr -d ' ') file"
```

```quiz id=bash-files-q1 type=predict skill=bash-files lang=bash
? What does this print?
~~~
printf 'a\nb\nc\n' > list.txt
count=0
while IFS= read -r item; do
    count=$((count + 1))
done < list.txt
echo "$count $(wc -l < list.txt | tr -d ' ')"
~~~
= 3 3
> The loop reads from the file in the current shell, so `count` keeps its value.
```

```quiz id=bash-files-q2 type=single skill=bash-files
? Which command appends a line to `log.txt` without erasing it?
+ `echo "done" >> log.txt`
- `echo "done" > log.txt`
- `echo "done" | log.txt`
- `echo "done" < log.txt`
> `>>` appends; `>` truncates the file first.
```

```exercise
bash-ex-organize
```

> [!SUMMARY]
> - `>` writes, `>>` appends; test files with `[ -f … ]`, `[ -d … ]`.
> - Read lines with `while IFS= read -r line; do …; done < file`.
> - Use `find` to search trees, here-docs for multi-line text, `trap … EXIT` for cleanup.
