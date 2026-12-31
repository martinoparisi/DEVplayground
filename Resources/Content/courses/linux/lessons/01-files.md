## One tree, starting at /

Linux (and macOS) organise everything in a single directory tree rooted at `/`. A few locations matter on every server:

| Path | Contains |
|------|----------|
| `/etc` | system configuration |
| `/var/log` | logs |
| `/home/<user>` (`~`) | users' personal files |
| `/usr/bin`, `/usr/local/bin` | programs |
| `/tmp` | temporary files |
| `/srv`, `/opt` | services and add-on software |

An **absolute** path starts with `/`; a **relative** path starts from the current directory. `.` is the current directory, `..` its parent, `~` your home.

## Moving around and making things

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

- `ls -l` long format, `-a` includes hidden files (names starting with `.`), `-h` human-readable sizes.
- `cp -r` copies directories; `rm -r` removes them — **there is no trash**, so double-check before `rm -rf`.

## Reading files

```bash
printf 'line %s\n' 1 2 3 4 5 6 7 8 9 10 > numbers.txt
head -n 3 numbers.txt
tail -n 2 numbers.txt
wc -l numbers.txt
cat numbers.txt | grep -c line
du -sh numbers.txt | cut -f1
```

`less file` pages through long files (`/` to search, `q` to quit); `tail -f log` follows a log as it grows.

> [!NOTE] Try it interactively
> These snippets run as scripts. For hands-on exploration open the **Playground › Code › Terminal** tab: a real shell in the same sandbox, inside your workspace folder.

```quiz id=lx-files-q1 type=single skill=lx-files
? You are in `/var/www/app/src`. Which path refers to `/var/www/app/logs`?
+ `../logs`
- `./logs`
- `/logs`
- `~/logs`
> `..` goes up to /var/www/app, then into logs.
```

```quiz id=lx-files-q2 type=predict skill=lx-files lang=bash
? What does this print?
~~~
mkdir -p demo/a/b/c
cd demo/a/b
cd ../..
ls
~~~
= a
> After going down into demo/a/b and back up two levels you're in `demo`, which contains only `a`.
```

```exercise
lx-ex-organize
```

> [!SUMMARY]
> - One tree from `/`; know `/etc`, `/var/log`, `~`, `/tmp`.
> - `pwd`, `cd`, `ls`, `mkdir -p`, `cp`, `mv`, `rm` (careful with `-r`).
> - `head`, `tail`, `wc`, `less`, `du` inspect files.
