## Leggere un traceback

Quando un errore non viene gestito, Python stampa un **traceback**: la catena di chiamate che ha portato all'errore. Leggilo **dal basso verso l'alto** — l'ultima riga dice *cosa* è andato storto, le righe sopra dicono *dove*:

```python error
def average(values):
    return sum(values) / len(values)

def report(scores):
    print("Average:", average(scores))

report([])
```

L'ultima riga, `ZeroDivisionError: division by zero`, è il tipo di errore con il messaggio. Subito sopra, il frame di `average` mostra la riga esatta. I frame più in alto mostrano chi l'ha chiamata: `report`, chiamata dal modulo. La correzione dipende dall'intenzione: una lista vuota deve essere un errore, o la media deve valere 0?

> [!TIP] Gli errori sono informazioni
> Il nome del tipo (`ValueError`, `KeyError`, `TypeError`, …) ti dice la *categoria* del problema. Imparare quelli comuni trasforma la maggior parte degli errori in correzioni veloci.

## Catturare le eccezioni

Alcuni fallimenti sono previsti: l'utente scrive lettere dove chiedevi un numero, un file manca, una richiesta di rete va in timeout. `try`/`except` permette al programma di gestirli invece di andare in crash:

```python stdin="twelve"
text = input("Quantity: ")
try:
    quantity = int(text)
    print("Ordered", quantity)
except ValueError:
    print(f"'{text}' is not a whole number")
```

Se qualcosa nel blocco `try` solleva un `ValueError`, Python salta al blocco `except` corrispondente e continua dopo. Il codice dopo la riga che fallisce, dentro il `try`, viene saltato.

Puoi gestire errori diversi in modo diverso, e usare `else` (eseguito quando non c'è stata nessuna eccezione) e `finally` (eseguito sempre — per fare pulizia):

```python
def safe_divide(a, b):
    try:
        result = a / b
    except ZeroDivisionError:
        return None
    except TypeError:
        return "numbers only"
    else:
        return round(result, 2)
    finally:
        print(f"tried {a!r} / {b!r}")

print(safe_divide(7, 2))
print(safe_divide(7, 0))
print(safe_divide("7", 2))
```

> [!MISTAKE] Catturare tutto
> `except:` o `except Exception:` attorno a un blocco grande nasconde i bug: un errore di battitura che solleva `NameError` verrebbe inghiottito in silenzio. Cattura le eccezioni **specifiche** che ti aspetti, attorno al pezzo di codice **più piccolo** che può sollevarle.

```quiz id=py-err-q1 type=predict skill=py-errors
? Che cosa stampa?
~~~
values = ["3", "x", "5"]
total = 0
for v in values:
    try:
        total += int(v)
    except ValueError:
        print("skip", v)
print(total)
~~~
= skip x
= 8
> Il valore non valido viene segnalato e saltato; il ciclo continua con l'elemento successivo. 3 + 5 = 8.
```

## Sollevare eccezioni

Le tue funzioni dovrebbero rifiutare a voce alta un input non valido invece di restituire risultati senza senso. `raise` crea un'eccezione:

```python
def set_age(age):
    if not 0 <= age <= 130:
        raise ValueError(f"age must be between 0 and 130, got {age}")
    return age

print(set_age(30))
try:
    set_age(-4)
except ValueError as error:
    print("Rejected:", error)
```

`except ValueError as error` lega l'oggetto eccezione, il cui messaggio puoi mostrare o registrare.

## EAFP contro LBYL

Il codice Python spesso preferisce *«è più facile chiedere scusa che permesso»* (provaci, gestisci l'eccezione) a *«guarda prima di saltare»* (controlla tutto prima). Per esempio, convertire con `int()` dentro un `try` è più semplice e più corretto che scrivere un tuo controllo «è un intero valido?», che dovrebbe gestire segni, spazi e altro.

```quiz id=py-err-q2 type=single skill=py-errors
? Leggendo un traceback, dove trovi il tipo di errore?
- Nella prima riga
+ Nell'ultima riga
- Nella riga con l'indentazione più profonda
> I traceback terminano con `TipoErrore: messaggio`. Le righe sopra ripercorrono le chiamate che hanno portato lì.
```

```quiz id=py-err-q3 type=multiple skill=py-errors
? Quali affermazioni sono vere? Seleziona tutte le risposte corrette.
+ Il blocco `finally` viene eseguito sia che ci sia stata un'eccezione sia che no
- `else` viene eseguito solo quando c'è stata un'eccezione
+ Il codice dopo la riga che fallisce, dentro il `try`, viene saltato
- Un `except:` senza tipo è il modo consigliato per gestire gli errori di input
> `else` viene eseguito quando **non** c'è stata nessuna eccezione. Un `except` senza tipo nasconde bug che non c'entrano.
```

```exercise
py-ex-safe-sum
```

> [!SUMMARY]
> - Leggi i traceback dal basso: tipo e messaggio dell'errore in fondo, catena delle chiamate sopra.
> - `try`/`except ErroreSpecifico` gestisce i fallimenti previsti; tieni piccolo il blocco `try`.
> - `else` viene eseguito in caso di successo, `finally` sempre.
> - `raise ValueError("…")` rifiuta un input non valido nelle tue funzioni.
