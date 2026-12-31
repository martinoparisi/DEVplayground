## Paths as objects

`pathlib.Path` represents file system paths. The `/` operator joins parts, and methods read the pieces you need — no string slicing:

```python
from pathlib import Path

report = Path("data") / "2026" / "sales.csv"
print(report)
print(report.name, report.stem, report.suffix)
print(report.parent, report.with_suffix(".json").name)
```

## Reading and writing files

`Path` has shortcuts for whole files. For larger files, `open()` in a `with` block reads line by line and always closes the file:

```python
from pathlib import Path

notes = Path("notes.txt")
notes.write_text("first line\nsecond line\n", encoding="utf-8")
print(notes.exists(), notes.read_text(encoding="utf-8").splitlines())

with notes.open("a", encoding="utf-8") as f:
    f.write("third line\n")

with notes.open(encoding="utf-8") as f:
    for number, line in enumerate(f, start=1):
        print(number, line.rstrip())

print(sorted(p.name for p in Path(".").glob("*.txt")))
```

Always pass `encoding="utf-8"`: the default depends on the system.

> [!NOTE] Where these examples write
> In Dev Playground, programs run in a temporary sandbox folder that is deleted afterwards, so these files never touch your own.

## JSON

JSON is the most common format for exchanging data. The `json` module converts between JSON text and Python objects: objects ↔ dicts, arrays ↔ lists, `true`/`false`/`null` ↔ `True`/`False`/`None`.

```python
import json

text = '{"name": "Ada", "languages": ["Python", "C"], "active": true, "manager": null}'
data = json.loads(text)
print(data["languages"][0], data["active"], data["manager"])

data["languages"].append("Rust")
print(json.dumps(data))
print(json.dumps({"b": 1, "a": [1, 2]}, indent=2, sort_keys=True))
```

`loads`/`dumps` work with strings (the **s** stands for *string*); `load`/`dump` read and write files:

```python
import json
from pathlib import Path

settings = {"theme": "dark", "font_size": 14}
with Path("settings.json").open("w", encoding="utf-8") as f:
    json.dump(settings, f)

with Path("settings.json").open(encoding="utf-8") as f:
    print(json.load(f) == settings)
```

```quiz id=py2-io-q1 type=predict skill=py2-io
? What does this print?
~~~
import json
print(json.dumps({"ok": True, "items": [], "next": None}))
~~~
= {"ok": true, "items": [], "next": null}
> JSON spells booleans in lower case and `None` as `null`; strings always use double quotes.
```

```quiz id=py2-io-q2 type=single skill=py2-io
? `Path("photos/cat.jpeg").stem` is…
- `"cat.jpeg"`
+ `"cat"`
- `".jpeg"`
- `"photos"`
> `stem` is the file name without its suffix; `name` includes the suffix and `parent` is the folder.
```

```quiz id=py2-io-q3 type=truefalse skill=py2-io
? `json.loads` reads JSON from an open file.
= false
> `loads` parses a **string**. To read from a file object use `json.load(f)`.
```

```exercise
py2-ex-json-report
```

> [!SUMMARY]
> - `Path` joins with `/` and exposes `name`, `stem`, `suffix`, `parent`.
> - Use `with open(...)` (or `Path.open`) and always set `encoding="utf-8"`.
> - `json.loads`/`dumps` for strings, `json.load`/`dump` for files; `indent` and `sort_keys` make output readable.
