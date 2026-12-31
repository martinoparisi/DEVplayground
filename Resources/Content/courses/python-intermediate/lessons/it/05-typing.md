## Suggerimenti per persone e strumenti

I type hint documentano cosa si aspetta e cosa restituisce una funzione. Rendono il codice più facile da leggere, e gli editor e i type checker (come **mypy** o **pyright**) li usano per trovare errori prima che il programma venga eseguito.

```python
def area(width: float, height: float) -> float:
    return width * height

def greet(name: str, excited: bool = False) -> str:
    return f"Hello, {name}{'!' if excited else '.'}"

print(area(3, 4.5), greet("Ada", excited=True))
```

## Collezioni e valori facoltativi

I tipi di collezione integrati accettano il tipo del loro contenuto tra parentesi quadre. `X | None` (oppure `Optional[X]`) dice che un valore può mancare:

```python
def average(scores: list[float]) -> float:
    return sum(scores) / len(scores)

def find_user(users: dict[int, str], user_id: int) -> str | None:
    return users.get(user_id)

ages: dict[str, int] = {"Ada": 36}
pair: tuple[str, int] = ("Grace", 85)
print(average([7.5, 8.0, 9.5]), find_user({1: "Ada"}, 2), ages, pair)
```

Quando una funzione restituisce `str | None`, a chi chiama viene ricordato di gestire il caso `None` — esattamente il tipo di bug che i type checker trovano.

## I hint non vengono controllati a runtime

L'interprete memorizza i hint ma **non li fa rispettare**:

```python
def double(n: int) -> int:
    return n * 2

print(double("ab"))
print(double.__annotations__)
```

`double("ab")` restituisce tranquillamente `"abab"`. Se ti serve una validazione a runtime, scrivi tu i controlli (o usa una libreria fatta apposta).

> [!NOTE] Dove i hint rendono di più
> I hint brillano ai confini: funzioni pubbliche, data class, tutto ciò che chiamano altre persone. Le variabili locali raramente ne hanno bisogno — il tipo di solito è ovvio.

```quiz id=py2-typing-q1 type=truefalse skill=py2-typing
? Chiamare `def f(x: int)` come `f("text")` solleva un `TypeError` a causa del hint.
= false
> Python ignora i hint quando esegue il codice. Solo gli strumenti esterni (type checker, editor) segnalano l'incongruenza.
```

```quiz id=py2-typing-q2 type=single skill=py2-typing
? Quale annotazione si adatta a una funzione che restituisce una lista di nomi, oppure `None` se il file manca?
- `-> list | str | None`
+ `-> list[str] | None`
- `-> [str] or None`
- `-> list(str) | None`
> `list[str]` è una lista i cui elementi sono stringhe; `| None` aggiunge il caso mancante.
```

```quiz id=py2-typing-q3 type=fill skill=py2-typing
? Completa il hint per un dizionario che associa i nomi dei prodotti ai prezzi: `prices: dict[str, ___]`
= float
> Le chiavi sono `str`, i valori sono numeri `float`.
```

> [!SUMMARY]
> - Annota i parametri con `nome: tipo` e i valori di ritorno con `-> tipo`.
> - Collezioni: `list[int]`, `dict[str, float]`, `tuple[str, int]`; valori mancanti: `X | None`.
> - I hint non vengono fatti rispettare a runtime — li usano type checker ed editor.
