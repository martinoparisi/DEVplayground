## Modules: code in other files

A **module** is a `.py` file whose functions and variables you can use from another file. Python ships with a large **standard library** of modules — *batteries included*. `import` loads a module; you access its contents with a dot:

```python
import math
import random
from datetime import date

print(math.sqrt(16), math.pi)
random.seed(7)
print(random.randint(1, 6))
print(date(2026, 11, 22).strftime("%A"))
```

`from module import name` brings a single name into your file so you can use it without the prefix. Prefer `import module` when names could clash or when the prefix makes the origin clearer.

| Module | Useful for |
|--------|-----------|
| `math` | `sqrt`, `floor`, `ceil`, `pi`, `isclose` |
| `random` | Random numbers, `choice`, `shuffle` (not for security) |
| `datetime` | Dates, times, durations |
| `pathlib` | File paths that work on every OS |
| `json` | Reading and writing JSON |
| `collections` | `Counter`, `defaultdict`, `deque` |
| `statistics` | `mean`, `median`, `stdev` |

> [!NOTE] Your own modules
> If you save helper functions in `utils.py`, another file in the same folder can `import utils` and call `utils.slugify(...)`. In the Playground, create a second file and try it. A file that should also run as a script guards its main code with `if __name__ == "__main__":` so that importing it does not execute that code.

## Writing and reading files

`open(path, mode)` returns a file object. Always use it with `with`, which **closes the file automatically** when the block ends, even if an error occurs:

```python
with open("notes.txt", "w", encoding="utf-8") as f:
    f.write("first line\n")
    f.write("second line\n")

with open("notes.txt", encoding="utf-8") as f:
    for line in f:
        print(line.strip())
```

| Mode | Meaning |
|------|---------|
| `"r"` | Read (default); fails if the file doesn't exist |
| `"w"` | Write; **empties** the file first, creates it if missing |
| `"a"` | Append to the end |

Iterating over a file yields one line at a time, including the trailing `\n` — hence `strip()`. `f.read()` returns the whole content as one string, and `f.readlines()` a list of lines.

> [!WARNING] `"w"` erases
> Opening an existing file with `"w"` deletes its content immediately. Use `"a"` to add, and double-check paths before writing.

> [!NOTE] Files in Dev Playground
> In sandboxed mode your program can create and read files only inside its own temporary folder, which is deleted after the run. That is enough to practise; real scripts that process your documents need host execution (Settings › Security).

```quiz id=py-file-q1 type=predict skill=py-files
? What does this print?
~~~
with open("log.txt", "w") as f:
    f.write("a\n")
with open("log.txt", "a") as f:
    f.write("b\n")
with open("log.txt", "w") as f:
    f.write("c\n")
with open("log.txt") as f:
    print(f.read().strip())
~~~
= c
> The third `open` uses `"w"`, which empties the file before writing, so only `c` remains.
```

## Files and errors

Opening a file that does not exist raises `FileNotFoundError` — handle it where a missing file is a normal situation:

```python
try:
    with open("settings.json") as f:
        text = f.read()
except FileNotFoundError:
    text = "{}"
print("Loaded:", text)
```

## JSON: structured data in files

The `json` module turns Python dicts and lists into text and back — the most common format for configuration and web APIs:

```python
import json

profile = {"name": "Ada", "languages": ["python", "sql"], "level": 3}
with open("profile.json", "w") as f:
    json.dump(profile, f, indent=2)

with open("profile.json") as f:
    loaded = json.load(f)
print(loaded["languages"][0], loaded == profile)
```

```quiz id=py-file-q2 type=single skill=py-files
? Why is `with open(...) as f:` preferred over `f = open(...)` followed by `f.close()`?
- It reads files faster
+ The file is closed even if an exception happens inside the block
- It is required for writing
- It creates the file if it is missing
> `with` guarantees cleanup. With a manual `close()`, an exception before it would leave the file open.
```

```quiz id=py-file-q3 type=fill skill=py-files
? Complete the import so that `sqrt(9)` works without a prefix: `from math ______ sqrt`
= import
> `from module import name`.
```

```exercise
py-ex-file-stats
```

> [!SUMMARY]
> - `import module` / `from module import name` reuse code; the standard library covers a lot.
> - Use `with open(path, mode, encoding="utf-8") as f:` — it always closes the file.
> - `"r"` reads, `"w"` overwrites, `"a"` appends; iterate a file line by line.
> - `json.dump` / `json.load` save and load dicts and lists.
