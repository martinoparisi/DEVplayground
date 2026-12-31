## Ogni valore ha un tipo

Il **tipo** di un valore decide cosa puoi farci. Puoi moltiplicare i numeri, ma che senso avrebbe moltiplicare due nomi? Python ha pochi tipi di base che userai di continuo:

| Tipo | Significato | Esempi |
|------|---------|----------|
| `int` | Numeri interi, di qualsiasi grandezza | `0`, `-7`, `2026`, `10**30` |
| `float` | Numeri con parte decimale | `3.14`, `-0.5`, `1e6` |
| `str` | Testo (una sequenza di caratteri) | `"hi"`, `'Ciao'`, `""` |
| `bool` | Valori di verità | `True`, `False` |

La funzione predefinita `type()` ti dice il tipo di qualsiasi valore:

```python
print(type(42))
print(type(3.0))
print(type("42"))
print(type(True))
```

Nota che `"42"` è uno `str`: le virgolette lo rendono testo, anche se i caratteri sono cifre.

## I tipi cambiano il significato degli operatori

Lo stesso operatore può significare cose diverse per tipi diversi. `+` somma i numeri ma **unisce** (concatena) le stringhe, e `*` ripete una stringa:

```python
print(2 + 3)
print("2" + "3")
print("ha" * 3)
```

Mescolarli senza convertire è un errore, perché Python si rifiuta di indovinare se volevi `"23"` o `5`:

```python error
age = 19
print("Next year you will be " + age + 1)
```

`TypeError: can only concatenate str (not "int") to str` — il programma ha provato a unire una stringa con un intero.

## Convertire tra tipi

Le funzioni di conversione costruiscono un valore di un tipo a partire da un altro:

```python
print(int("42") + 1)
print(float("2.5") * 2)
print(str(19) + " years")
print(int(7.9))
print(round(7.9))
```

`int(7.9)` **tronca** verso lo zero, dando `7`; `round(7.9)` arrotonda all'intero più vicino, dando `8`. La conversione fallisce in modo esplicito quando il testo non è un numero valido: `int("seven")` solleva un `ValueError`.

```quiz id=py-types-q1 type=predict skill=py-variables
? Che cosa stampa?
~~~
a = "5"
b = 2
print(a * b)
print(int(a) * b)
~~~
= 55
= 10
> `"5" * 2` ripete la stringa, dando `55`. Dopo `int(a)` il valore è il numero 5, quindi il prodotto è 10.
```

## I float sono approssimazioni

I float sono memorizzati in binario con precisione limitata, quindi molte frazioni decimali non si possono rappresentare esattamente:

```python
print(0.1 + 0.2)
print(0.1 + 0.2 == 0.3)
print(round(0.1 + 0.2, 2) == 0.3)
```

Non è un bug di Python: succede in ogni linguaggio che usa la virgola mobile IEEE-754. Per i soldi, di solito i programmi memorizzano i centesimi come interi, oppure usano il modulo `decimal` di Python.

> [!WARNING] Confrontare i float
> Evita `==` tra risultati di calcoli con i float. Confronta con una tolleranza (`abs(a - b) < 1e-9`) oppure arrotonda prima.

## Booleani

`bool` ha esattamente due valori, `True` e `False` (con la maiuscola). Sono il risultato dei confronti e guidano ogni decisione di un programma:

```python
print(3 > 2)
print("apple" == "Apple")
print(type(10 > 5))
```

I booleani sono anche numeri travestiti: `True` si comporta come `1` e `False` come `0`, quindi `sum([True, True, False])` vale `2` — un modo comodo per contare quante condizioni sono vere.

```quiz id=py-types-q2 type=single skill=py-variables
? Che cos'è `type(input("Age? "))` quando l'utente scrive `19`?
- `int`
+ `str`
- `float`
- Dipende da cosa scrive l'utente
> `input()` restituisce sempre una stringa. Devi convertirla con `int()` per fare calcoli.
```

```quiz id=py-types-q3 type=multiple skill=py-variables
? Quali espressioni sollevano un errore? Seleziona tutte le risposte corrette.
+ `"Score: " + 10`
- `"Score: " + str(10)`
+ `int("3.5")`
- `float("3.5")`
> Unire `str` e `int` richiede una conversione esplicita. `int()` accetta solo testo che sembra un numero intero; usa prima `float()`, oppure `int(float("3.5"))`.
```

> [!MISTAKE] Dimenticare di convertire l'input
> `input()` restituisce testo. `input("Age? ") + 1` fallisce, e `input("A? ") + input("B? ")` unisce testo (`"2" + "3"` → `"23"`) invece di sommare.

```exercise
py-ex-temperature
```

> [!SUMMARY]
> - I tipi di base sono `int`, `float`, `str` e `bool`; `type()` li rivela.
> - Gli operatori dipendono dai tipi: `+` somma i numeri ma unisce le stringhe.
> - Converti esplicitamente con `int()`, `float()`, `str()`; un testo non valido solleva `ValueError`.
> - I float sono approssimati: non confrontarli con `==`.
