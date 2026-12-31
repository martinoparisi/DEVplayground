---
id: lx-ex-organize
title: Set up a project tree
kind: write
difficulty: beginner
runtime: bash
lesson: lx-files
skills: lx-files
---
## Description
Write a script that builds this structure in the current directory, with the given file contents:

```text
shop/
├── README.md        "# Shop"
├── src/
│   └── app.py       "print('shop')"
└── config/
    └── app.conf     "port=8080"
```

Then create a copy of `config/app.conf` named `config/app.conf.bak`, and finally move `README.md` into a new folder `shop/docs`.

## Objective
Create directories and files, copy and move with the core commands.

## Starter
```bash
mkdir shop
```

## Solution
```bash
set -e
mkdir -p shop/src shop/config shop/docs
echo "# Shop" > shop/README.md
echo "print('shop')" > shop/src/app.py
echo "port=8080" > shop/config/app.conf
cp shop/config/app.conf shop/config/app.conf.bak
mv shop/README.md shop/docs/
```

## Explanation
`mkdir -p` creates nested directories in one go. Redirection writes the files, `cp` duplicates the configuration and `mv` moves the README into `docs`.

## Hints
1. `mkdir -p shop/src shop/config shop/docs`.
2. `echo "..." > path` writes each file.
3. `cp` the config, then `mv shop/README.md shop/docs/`.

## Tests
```test name="Structure"
@@append
find shop -type f | sort
@@expect
shop/config/app.conf
shop/config/app.conf.bak
shop/docs/README.md
shop/src/app.py
```
```test name="Contents"
@@append
cat shop/docs/README.md shop/src/app.py shop/config/app.conf.bak
@@expect
# Shop
print('shop')
port=8080
```
