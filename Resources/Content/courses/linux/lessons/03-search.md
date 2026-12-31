## find: search the tree

`find PATH CONDITIONS ACTIONS` walks a directory tree and tests every entry:

```bash
mkdir -p site/css site/js site/img logs
touch site/index.html site/css/main.css site/js/app.js site/js/vendor.min.js logs/app.log logs/old.log
echo "lots of data" > logs/big.log
find site -name '*.js' | sort                       # by name pattern (quote the glob!)
find . -type d -name 'c*' | sort                    # directories only
find logs -type f -size +0 | sort                   # non-empty files
find . -type f -name '*.log' ! -name 'app.log' | sort   # ! negates a test
```

Common tests: `-name`/`-iname` (case-insensitive), `-type f|d|l`, `-size +10M`, `-mtime -7` (modified in the last 7 days), `-newer file`, `-path '*/node_modules/*' -prune`. Actions: `-print` (default), `-delete`, `-exec cmd {} +`.

## xargs: feed results to a command

`xargs` turns lines of input into arguments. With `-print0`/`-0`, names are separated by NUL bytes, so spaces and newlines in file names are safe:

```bash
mkdir -p docs
printf 'alpha\nbeta\n' > "docs/first note.txt"
printf 'gamma\n' > docs/second.txt
find docs -name '*.txt' -print0 | xargs -0 wc -l | sort
find docs -name '*.txt' -exec grep -l 'beta' {} +
```

## Archives and checksums

`tar` bundles files into one archive (`c` create, `x` extract, `t` list, `z` gzip, `f` file name); checksums verify that a download or backup is intact:

```bash
mkdir -p data && printf 'id,value\n1,42\n' > data/report.csv && echo "notes" > data/readme.txt
tar -czf backup.tar.gz data
tar -tzf backup.tar.gz | sort
shasum -a 256 backup.tar.gz | cut -c1-16 | grep -c .
mkdir restore && tar -xzf backup.tar.gz -C restore
diff -r data restore/data && echo "restore identical"
```

> [!NOTE] BSD and GNU
> macOS has BSD versions of these tools; Linux servers have GNU versions. Everyday options are the same, but some differ (`sha256sum` on Linux vs `shasum -a 256` on macOS, `sed -i ''` vs `sed -i`, `stat -c` vs `stat -f`).

```quiz id=lx-search-q1 type=single skill=lx-search
? Why quote the pattern in `find . -name '*.log'`?
+ So the shell doesn't expand `*.log` itself before find sees it
- Quotes make find case-insensitive
- find requires quotes around every argument
- To search inside the files
> Unquoted, the shell may replace *.log with matching names in the current folder.
```

```quiz id=lx-search-q2 type=single skill=lx-search
? Which command lists the contents of `site.tar.gz` without extracting it?
+ `tar -tzf site.tar.gz`
- `tar -xzf site.tar.gz`
- `tar -czf site.tar.gz`
- `cat site.tar.gz`
> t = list, z = gzip, f = the archive file.
```

```exercise
lx-ex-cleanup
```

> [!SUMMARY]
> - `find` searches by name, type, size and time, and can `-delete` or `-exec`.
> - `-print0 | xargs -0` handles any file name safely.
> - `tar -czf/-tzf/-xzf` creates, lists and extracts archives; checksums verify integrity.
