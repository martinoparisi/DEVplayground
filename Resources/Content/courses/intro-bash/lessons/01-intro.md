## Commands and variables

A shell script is a sequence of commands, exactly as you would type them in Terminal. Variables are assigned **without spaces** around `=` and read with `$`:

```bash
name="Dev Playground"
count=3
echo "Hello from $name"
echo "Next: $((count + 1))"
today=$(date +%Y)
echo "Year: $today"
```

`$((...))` does integer arithmetic; `$(command)` captures a command's output (*command substitution*).

> [!MISTAKE] Spaces around =
> `count = 3` runs a command named `count` with arguments `=` and `3`. Assignments have no spaces.

## Quote your variables

Unquoted variables are split on whitespace and glob-expanded. Quoting keeps a value intact:

```bash
file="my notes.txt"
touch "$file"
ls -1
for word in $file; do echo "unquoted piece: $word"; done
for word in "$file"; do echo "quoted: $word"; done
```

The rule of thumb: **always** write `"$var"` unless you specifically want splitting. Single quotes `'…'` disable all expansion; double quotes `"…"` allow `$var` and `$(…)`.

## Exit codes and conditions

Every command returns an **exit code**: `0` means success, anything else failure. `if` runs a command and checks its exit code; `[[ ... ]]` is a command for tests:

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

Numeric comparisons use `-eq -ne -lt -le -gt -ge`; strings use `==`, `!=`, `-z` (empty).

```quiz id=bash-intro-q1 type=predict skill=bash-basics lang=bash
? What does this print?
~~~
a=5
b="5"
if [[ $a -eq $b ]]; then echo same; else echo different; fi
echo $((a * 2 + 1))
~~~
= same
= 11
> Shell variables are strings; `-eq` compares them as integers.
```

## Loops and pipes

A **pipe** `|` sends one command's output to the next command's input. Small tools combined this way answer surprisingly complex questions:

```bash
printf 'apple\nbanana\napple\ncherry\napple\n' > fruits.txt
sort fruits.txt | uniq -c | sort -rn | head -n 1
for f in apple cherry; do
  echo "$f: $(grep -c "^$f$" fruits.txt)"
done
```

`sort | uniq -c | sort -rn` counts and ranks lines — the shell's classic "top N" pipeline.

> [!TIP] Safer scripts
> Start scripts with `set -euo pipefail`: stop on errors (`-e`), on unset variables (`-u`), and when any command in a pipeline fails. Check scripts with ShellCheck.

```quiz id=bash-intro-q2 type=single skill=bash-basics
? What exit code means success?
+ 0
- 1
- -1
- Any non-zero value
> Zero is success; non-zero codes describe failures.
```

```quiz id=bash-intro-q3 type=single skill=bash-basics
? `msg='Total: $count'` — what does `echo "$msg"` print?
+ `Total: $count` literally
- `Total:` followed by the value of count
> Single quotes prevent expansion when the string is created.
```

```exercise
bash-ex-word-stats
```

> [!SUMMARY]
> - `var=value` (no spaces), read with `"$var"`; `$((…))` math, `$(…)` command output.
> - Always quote expansions.
> - Exit code 0 = success; `if`, `[[ … ]]`, `&&`, `||` branch on it.
> - Pipes combine small tools; `set -euo pipefail` makes scripts fail fast.
