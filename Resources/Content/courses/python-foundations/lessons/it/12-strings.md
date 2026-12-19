## Le stringhe sono sequenze

Una stringa è una sequenza di caratteri, quindi vale tutto ciò che hai imparato su indici e slice delle liste:

```python
word = "Playground"
print(word[0], word[-1], len(word))
print(word[:4], word[4:])
print(word[::-1])
for ch in "abc":
    print(ch.upper(), end="")
print()
```

`word[::-1]` inverte una stringa — un passo di -1 cammina all'indietro.

## Le stringhe sono immutabili

A differenza delle liste, le stringhe non si possono cambiare sul posto. Ogni metodo che «modifica» restituisce una **nuova** stringa e lascia intatta l'originale:

```python
name = "ada"
name.upper()
print(name)
name = name.upper()
print(name)
```

> [!MISTAKE] Chiamare un metodo e ignorare il risultato
> `text.strip()` da solo su una riga non serve a niente. Assegnalo: `text = text.strip()`.

```python error
city = "rome"
city[0] = "R"
```

## I metodi essenziali

| Metodo | Cosa fa | Esempio → risultato |
|--------|------|------------------|
| `strip()` | Toglie gli spazi ai lati | `"  hi \n".strip()` → `"hi"` |
| `lower()` / `upper()` / `title()` | Cambia maiuscole/minuscole | `"ada lovelace".title()` → `"Ada Lovelace"` |
| `split(sep)` | Spezza in una lista | `"a,b,c".split(",")` → `["a", "b", "c"]` |
| `sep.join(list)` | Incolla una lista di stringhe | `"-".join(["a", "b"])` → `"a-b"` |
| `replace(old, new)` | Sostituisce | `"1,5".replace(",", ".")` → `"1.5"` |
| `startswith` / `endswith` | Controlla inizio e fine | `"photo.jpg".endswith(".jpg")` → `True` |
| `find(sub)` | Posizione oppure -1 | `"banana".find("na")` → `2` |
| `count(sub)` | Occorrenze | `"banana".count("a")` → `3` |
| `isdigit()` / `isalpha()` | Controlli sui caratteri | `"42".isdigit()` → `True` |

I metodi si possono **concatenare**, perché ognuno restituisce una stringa:

```python
raw = "   Ada LOVELACE, Mathematician  "
clean = raw.strip().lower().replace(",", "")
print(clean)
print(clean.split())
print(" ".join(word.capitalize() for word in clean.split()))
```

```quiz id=py-str-q1 type=predict skill=py-strings
? Che cosa stampa?
~~~
s = "  Hello, World  "
t = s.strip().replace("World", "Python")
print(t, len(s), len(t))
~~~
= Hello, Python 16 13
> `s` non cambia (16 caratteri, spazi compresi); `t` è la copia ripulita e sostituita.
```

## Normalizzare il testo prima di confrontarlo

Gli utenti scrivono la stessa cosa in modi diversi — `"Yes"`, `" yes "`, `"YES"`. Normalizza prima di confrontare:

```python stdin="  YES "
answer = input("Continue? ").strip().lower()
if answer in ("y", "yes"):
    print("Continuing")
else:
    print("Stopped")
```

## Costruire stringhe in modo efficiente

Unire una lista con `join` è più chiaro e più veloce che sommare stringhe in un ciclo:

```python
parts = []
for n in range(1, 6):
    parts.append(str(n * n))
print(", ".join(parts))
```

```quiz id=py-str-q2 type=single skill=py-strings
? Che cosa dà `"2026-11-22".split("-")`?
- `["2026", "-", "11", "-", "22"]`
+ `["2026", "11", "22"]`
- `[2026, 11, 22]`
- `"2026 11 22"`
> `split` toglie il separatore e restituisce una lista di **stringhe**; convertile con `int()` se ti servono numeri.
```

```quiz id=py-str-q3 type=fill skill=py-strings
? Completa l'espressione che trasforma `["a", "b", "c"]` in `"a+b+c"`: `"+".____(letters)`
= join
== .join
> `join` si chiama sul separatore e riceve la lista.
```

```exercise
py-ex-palindrome
```

> [!SUMMARY]
> - Le stringhe supportano indici, slice (`s[::-1]` inverte) e iterazione.
> - Le stringhe sono immutabili: i metodi restituiscono nuove stringhe — riassegna il risultato.
> - `strip`, `lower`, `split`, `join`, `replace`, `find`, `startswith` coprono gran parte del lavoro sul testo.
> - Normalizza l'input dell'utente (`strip().lower()`) prima di confrontarlo.
