---
id: bash-ex-organize
title: Organize files by extension
kind: write
difficulty: intermediate
runtime: bash
lesson: bash-files
skills: bash-files
---
## Description
The tests create a folder `inbox` with some files. Write a function `organize DIR` that moves every regular file directly inside `DIR` into a sub-folder named after its extension (`report.pdf` → `DIR/pdf/report.pdf`). Files without an extension go to `DIR/other`. Then print one line per sub-folder, sorted, as `ext: N`.

## Objective
Loop over files safely (names may contain spaces), use parameter expansion and `mkdir -p`.

## Starter
```bash
#!/bin/bash
organize() {
    ls "$1"
}
```

## Solution
```bash
#!/bin/bash
organize() {
    local dir="$1" file name ext
    for file in "$dir"/*; do
        [ -f "$file" ] || continue
        name=${file##*/}
        if [[ "$name" == *.* ]]; then ext=${name##*.}; else ext=other; fi
        mkdir -p "$dir/$ext"
        mv "$file" "$dir/$ext/"
    done
    for sub in "$dir"/*/; do
        [ -d "$sub" ] || continue
        sub=${sub%/}
        echo "${sub##*/}: $(find "$sub" -type f | wc -l | tr -d ' ')"
    done
}
```

## Explanation
The glob `"$dir"/*` handles names with spaces safely (unlike parsing `ls`). `${name##*.}` keeps what follows the last dot. Globs expand in sorted order, so the summary is already alphabetical.

## Hints
1. Loop with `for file in "$dir"/*` and skip non-files with `[ -f "$file" ] || continue`.
2. `${file##*/}` is the file name, `${name##*.}` its extension; check `[[ "$name" == *.* ]]`.
3. `mkdir -p` then `mv`; finally count files in each sub-folder.

## Tests
```test name="Mixed files"
@@append
mkdir -p inbox
touch inbox/report.pdf "inbox/holiday photo.jpg" inbox/cv.pdf inbox/notes.txt inbox/Makefile
organize inbox
ls "inbox/jpg"
@@expect
jpg: 1
other: 1
pdf: 2
txt: 1
holiday photo.jpg
```
