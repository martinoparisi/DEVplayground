## Moduli: codice in altri file

Un **modulo** è un file `.py` di cui puoi usare funzioni e variabili da un altro file. Python include una grande **libreria standard** di moduli — *batterie incluse*. `import` carica un modulo; accedi al suo contenuto con il punto:

```python
import math
import random
from datetime import date

print(math.sqrt(16), math.pi)
random.seed(7)
print(random.randint(1, 6))
print(date(2026, 11, 22).strftime("%A"))
```

`from module import name` porta un singolo nome nel tuo file, così puoi usarlo senza prefisso. Preferisci `import module` quando i nomi potrebbero scontrarsi o quando il prefisso rende più chiara la provenienza.

| Modulo | Utile per |
|--------|-----------|
| `math` | `sqrt`, `floor`, `ceil`, `pi`, `isclose` |
| `random` | Numeri casuali, `choice`, `shuffle` (non per la sicurezza) |
| `datetime` | Date, orari, durate |
| `pathlib` | Percorsi di file che funzionano su ogni sistema |
| `json` | Leggere e scrivere JSON |
| `collections` | `Counter`, `defaultdict`, `deque` |
| `statistics` | `mean`, `median`, `stdev` |

> [!NOTE] I tuoi moduli
> Se salvi funzioni di supporto in `utils.py`, un altro file nella stessa cartella può fare `import utils` e chiamare `utils.slugify(...)`. Nel Playground, crea un secondo file e prova. Un file che deve anche funzionare come script protegge il suo codice principale con `if __name__ == "__main__":`, così importarlo non esegue quel codice.

## Scrivere e leggere file

`open(path, mode)` restituisce un oggetto file. Usalo sempre con `with`, che **chiude il file automaticamente** alla fine del blocco, anche in caso di errore:

```python
with open("notes.txt", "w", encoding="utf-8") as f:
    f.write("first line\n")
    f.write("second line\n")

with open("notes.txt", encoding="utf-8") as f:
    for line in f:
        print(line.strip())
```

| Modalità | Significato |
|------|---------|
| `"r"` | Lettura (predefinita); fallisce se il file non esiste |
| `"w"` | Scrittura; prima **svuota** il file, lo crea se manca |
| `"a"` | Aggiunge in fondo |

Iterare su un file produce una riga alla volta, compreso il `\n` finale — da qui `strip()`. `f.read()` restituisce tutto il contenuto come un'unica stringa, e `f.readlines()` una lista di righe.

> [!WARNING] `"w"` cancella
> Aprire un file esistente con `"w"` ne cancella subito il contenuto. Usa `"a"` per aggiungere, e ricontrolla i percorsi prima di scrivere.

> [!NOTE] I file in Dev Playground
> In modalità sandbox il tuo programma può creare e leggere file solo dentro la sua cartella temporanea, che viene eliminata dopo l'esecuzione. Basta per esercitarsi; gli script reali che elaborano i tuoi documenti hanno bisogno dell'esecuzione sull'host (Impostazioni › Sicurezza).

```quiz id=py-file-q1 type=predict skill=py-files
? Che cosa stampa?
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
> La terza `open` usa `"w"`, che svuota il file prima di scrivere, quindi resta solo `c`.
```

## File ed errori

Aprire un file che non esiste solleva `FileNotFoundError` — gestiscilo dove un file mancante è una situazione normale:

```python
try:
    with open("settings.json") as f:
        text = f.read()
except FileNotFoundError:
    text = "{}"
print("Loaded:", text)
```

## JSON: dati strutturati nei file

Il modulo `json` trasforma dizionari e liste Python in testo e viceversa — il formato più comune per configurazioni e API web:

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
? Perché `with open(...) as f:` è preferibile a `f = open(...)` seguito da `f.close()`?
- Legge i file più velocemente
+ Il file viene chiuso anche se dentro il blocco avviene un'eccezione
- È obbligatorio per scrivere
- Crea il file se manca
> `with` garantisce la pulizia. Con una `close()` manuale, un'eccezione prima di essa lascerebbe il file aperto.
```

```quiz id=py-file-q3 type=fill skill=py-files
? Completa l'import in modo che `sqrt(9)` funzioni senza prefisso: `from math ______ sqrt`
= import
> `from modulo import nome`.
```

```exercise
py-ex-file-stats
```

> [!SUMMARY]
> - `import module` / `from module import name` riusano codice; la libreria standard copre moltissimo.
> - Usa `with open(path, mode, encoding="utf-8") as f:` — chiude sempre il file.
> - `"r"` legge, `"w"` sovrascrive, `"a"` aggiunge; leggi un file riga per riga iterandolo.
> - `json.dump` / `json.load` salvano e caricano dizionari e liste.
