## Pulizia garantita con with

Alcune risorse vanno rilasciate in ogni caso: file chiusi, lock rilasciati, connessioni restituite. Un blocco `with` lo garantisce — la pulizia viene eseguita quando il blocco termina normalmente **e** quando ne esce un'eccezione:

```python
from pathlib import Path

Path("log.txt").write_text("hello\n", encoding="utf-8")
try:
    with open("log.txt", encoding="utf-8") as f:
        print(f.readline().strip())
        raise RuntimeError("something broke")
except RuntimeError as err:
    print("caught:", err)
print("closed:", f.closed)
```

## Scrivere un context manager

Qualsiasi oggetto con `__enter__` e `__exit__` funziona con `with`. Il modo più rapido per scriverne uno è `contextlib.contextmanager`: tutto ciò che sta prima di `yield` è la preparazione, tutto ciò che sta dopo (in un `finally`) è la pulizia.

```python
from contextlib import contextmanager
import time

@contextmanager
def timer(label):
    start = time.perf_counter()
    try:
        yield
    finally:
        elapsed = time.perf_counter() - start
        print(f"{label}: {'fast' if elapsed < 1 else 'slow'}")

with timer("sum"):
    total = sum(range(100_000))
print(total)
```

Il valore dopo `yield` (se c'è) è quello che riceve `as`:

```python
from contextlib import contextmanager

@contextmanager
def indented(lines, prefix="  "):
    buffer = []
    yield buffer
    lines.extend(prefix + line for line in buffer)

output = ["Report:"]
with indented(output) as section:
    section.append("item one")
    section.append("item two")
print("\n".join(output))
```

```quiz id=py2-ctx-q1 type=predict skill=py2-robust
? Che cosa stampa?
~~~
from contextlib import contextmanager

@contextmanager
def tag(name):
    print(f"<{name}>", end="")
    yield
    print(f"</{name}>", end="")

with tag("b"):
    print("bold", end="")
print()
~~~
= <b>bold</b>
> Il codice prima di `yield` viene eseguito entrando nel blocco, il corpo stampa, poi il codice dopo `yield` viene eseguito all'uscita.
```

## Le tue eccezioni

Le eccezioni integrate descrivono problemi generici. Per i fallimenti propri del tuo programma, definisci classi che ereditano da `Exception` — idealmente una classe base per pacchetto, così chi chiama può catturarle tutte in una volta:

```python
class AppError(Exception):
    """Base class for this app's errors."""

class ConfigError(AppError):
    pass

class PaymentError(AppError):
    def __init__(self, amount, reason):
        super().__init__(f"payment of {amount} failed: {reason}")
        self.amount = amount

for error in [ConfigError("missing API key"), PaymentError(9.99, "card expired")]:
    try:
        raise error
    except AppError as err:
        print(type(err).__name__, "-", err)
```

## Concatenare con raise … from

Quando catturi un errore di basso livello e ne sollevi uno più significativo, conserva l'originale come **causa** con `from`. Il traceback mostra allora entrambi:

```python
import json

class ConfigError(Exception):
    pass

def load_config(text):
    try:
        return json.loads(text)
    except json.JSONDecodeError as err:
        raise ConfigError("the settings file is not valid JSON") from err

try:
    load_config("{oops}")
except ConfigError as err:
    print(err)
    print("caused by:", type(err.__cause__).__name__)
```

> [!MISTAKE] Inghiottire gli errori
> `except Exception: pass` nasconde i bug. Cattura le eccezioni specifiche che sai gestire, e lascia propagare le altre.

```quiz id=py2-ctx-q2 type=truefalse skill=py2-robust
? Se dentro un blocco `with open(...)` viene sollevata un'eccezione, il file resta aperto.
= false
> L'`__exit__` del file viene eseguito durante l'eccezione, quindi il file viene chiuso prima che l'eccezione prosegua verso l'alto.
```

```quiz id=py2-ctx-q3 type=single skill=py2-robust
? Perché dare ai tuoi errori una classe base comune come `AppError`?
- Li rende più veloci da sollevare
+ Chi chiama può gestire ogni errore della tua app con un solo `except AppError`
- Python lo richiede per le eccezioni personalizzate
- Impedisce che venga stampato il traceback
> Una gerarchia lascia scegliere a chi chiama: catturare un errore specifico, oppure tutti gli errori dell'app insieme.
```

```exercise
py2-ex-transaction
```

> [!SUMMARY]
> - `with` garantisce la pulizia, anche quando si verificano eccezioni.
> - `@contextmanager`: preparazione prima di `yield`, pulizia dopo (in `finally` quando deve essere sempre eseguita).
> - Definisci una gerarchia di eccezioni con radice in un'unica classe base.
> - `raise NuovoErrore(...) from err` conserva l'errore originale come causa.
