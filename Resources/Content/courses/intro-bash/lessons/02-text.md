## Everything is text

Unix tools read lines of text and write lines of text, so they combine through pipes. A handful of them covers most data wrangling:

| Tool | Does |
|------|------|
| `grep pattern` | keep lines matching a pattern (`-i` ignore case, `-v` invert, `-c` count, `-E` extended regex) |
| `cut -d, -f2` | pick fields by delimiter |
| `sort` / `sort -n` / `sort -r` | sort lines (numerically, reversed) |
| `uniq -c` | count adjacent duplicate lines (sort first!) |
| `tr 'a-z' 'A-Z'` | translate or delete characters |
| `sed 's/old/new/g'` | edit lines with substitutions |
| `awk '{ ... }'` | a small language for columns and arithmetic |
| `wc -l`, `head -n`, `tail -n` | count, first lines, last lines |

## grep and sed

```bash
log=$'INFO start\nERROR disk full\nINFO retry\nerror timeout\nWARN slow'

echo "$log" | grep -i error                 # case-insensitive match
echo "$log" | grep -vc INFO                 # count lines WITHOUT INFO
echo "$log" | grep -E '^(ERROR|WARN)'       # extended regex with alternation
echo "$log" | sed 's/INFO/info/'            # replace first match per line
echo "$log" | sed -E 's/^([A-Z]+) (.*)$/[\1] \2/' | head -n 2   # capture groups
```

`$'...'` lets you write `\n` inside a string. `sed -E` enables extended regular expressions, where `( )` capture groups that `\1`, `\2` reuse.

## awk: columns and totals

`awk` splits each line into fields `$1`, `$2`, … (on whitespace by default, or `-F,` for commas). A program is a list of `pattern { action }` blocks; `END` runs after the last line:

```bash
sales=$'Ada,book,12\nLinus,laptop,900\nAda,pen,3\nGrace,book,15'

echo "$sales" | awk -F, '{ total += $3 } END { print "total", total }'
echo "$sales" | awk -F, '$3 > 10 { print $1 " bought a " $2 }'
echo "$sales" | awk -F, '{ spent[$1] += $3 } END { for (n in spent) print n, spent[n] }' | sort
```

`spent[$1] += $3` uses an awk **associative array**; because awk iterates arrays in no particular order, the output is piped through `sort`.

## The classic frequency pipeline

Counting things is `sort | uniq -c | sort -rn`:

```bash
words="the cat and the hat and the bat"
echo "$words" | tr ' ' '\n' | sort | uniq -c | sort -rn | head -n 2
```

```quiz id=bash-text-q1 type=predict skill=bash-text lang=bash
? What does this print?
~~~
printf 'b 2\na 5\nc 1\na 1\n' | awk '{ sum[$1] += $2 } END { print sum["a"], sum["b"], sum["c"] }'
~~~
= 6 2 1
> awk sums the second column per key in the first column.
```

```quiz id=bash-text-q2 type=single skill=bash-text
? Why does `uniq -c` usually follow `sort`?
+ uniq only merges *adjacent* duplicate lines
- uniq requires numbers
- sort removes duplicates on its own
> Without sorting, equal lines that aren't next to each other are counted separately.
```

```exercise
bash-ex-log-report
```

> [!SUMMARY]
> - grep filters, sed edits, cut picks fields, tr translates characters.
> - awk handles columns, conditions and totals; `END` runs after the input.
> - `sort | uniq -c | sort -rn` is the standard frequency count.
