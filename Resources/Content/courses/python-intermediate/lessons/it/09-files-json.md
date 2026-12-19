## I percorsi come oggetti

`pathlib.Path` rappresenta i percorsi del file system. L'operatore `/` unisce le parti, e i metodi leggono i pezzi che ti servono — senza tagliare stringhe:

```python
from pathlib import Path

report = Path("data") / "2026" / "sales.csv"
print(report)
print(report.name, report.stem, report.suffix)
print(report.parent, report.with_suffix(".json").name)
```

## Leggere e scrivere file

`Path` ha scorciatoie per i file interi. Per i file più grandi, `open()` in un blocco `with` legge riga per riga e chiude sempre il file:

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

Passa sempre `encoding="utf-8"`: il valore predefinito dipende dal sistema.

> [!NOTE] Dove scrivono questi esempi
> In Dev Playground i programmi girano in una cartella temporanea della sandbox che viene cancellata alla fine, quindi questi file non toccano mai i tuoi.

## JSON

JSON è il formato più comune per scambiare dati. Il modulo `json` converte tra testo JSON e oggetti Python: oggetti ↔ dizionari, array ↔ liste, `true`/`false`/`null` ↔ `True`/`False`/`None`.

```python
import json

text = '{"name": "Ada", "languages": ["Python", "C"], "active": true, "manager": null}'
data = json.loads(text)
print(data["languages"][0], data["active"], data["manager"])

data["languages"].append("Rust")
print(json.dumps(data))
print(json.dumps({"b": 1, "a": [1, 2]}, indent=2, sort_keys=True))
```

`loads`/`dumps` lavorano con le stringhe (la **s** sta per *string*); `load`/`dump` leggono e scrivono file:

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
? Che cosa stampa?
~~~
import json
print(json.dumps({"ok": True, "items": [], "next": None}))
~~~
= {"ok": true, "items": [], "next": null}
> JSON scrive i booleani in minuscolo e `None` come `null`; le stringhe usano sempre le virgolette doppie.
```

```quiz id=py2-io-q2 type=single skill=py2-io
? `Path("photos/cat.jpeg").stem` è…
- `"cat.jpeg"`
+ `"cat"`
- `".jpeg"`
- `"photos"`
> `stem` è il nome del file senza suffisso; `name` include il suffisso e `parent` è la cartella.
```

```quiz id=py2-io-q3 type=truefalse skill=py2-io
? `json.loads` legge JSON da un file aperto.
= false
> `loads` analizza una **stringa**. Per leggere da un oggetto file usa `json.load(f)`.
```

```exercise
py2-ex-json-report
```

> [!SUMMARY]
> - `Path` unisce con `/` ed espone `name`, `stem`, `suffix`, `parent`.
> - Usa `with open(...)` (o `Path.open`) e imposta sempre `encoding="utf-8"`.
> - `json.loads`/`dumps` per le stringhe, `json.load`/`dump` per i file; `indent` e `sort_keys` rendono leggibile l'output.
