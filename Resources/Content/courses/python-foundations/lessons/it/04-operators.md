## Operatori aritmetici

Un'**espressione** è qualsiasi cosa che Python può valutare ottenendo un valore: `3`, `price * 2`, `len(name) > 3`. Gli operatori combinano espressioni più piccole in espressioni più grandi.

| Operatore | Significato | Esempio | Risultato |
|----------|---------|---------|--------|
| `+` `-` `*` | Somma, sottrazione, moltiplicazione | `7 * 3` | `21` |
| `/` | Divisione (sempre un float) | `7 / 2` | `3.5` |
| `//` | Divisione intera | `7 // 2` | `3` |
| `%` | Resto (modulo) | `7 % 2` | `1` |
| `**` | Potenza | `2 ** 10` | `1024` |

`//` e `%` vanno in coppia: per i numeri positivi, `a == (a // b) * b + a % b`. Risolvono problemi quotidiani come le conversioni di unità:

```python
total_seconds = 7384
hours = total_seconds // 3600
minutes = (total_seconds % 3600) // 60
seconds = total_seconds % 60
print(hours, minutes, seconds)
```

`%` serve anche a verificare la divisibilità: `n % 2 == 0` è vero esattamente quando `n` è pari, e `n % 10` dà l'ultima cifra di `n`.

```quiz id=py-op-q1 type=predict skill=py-operators
? Che cosa stampa?
~~~
print(17 // 5, 17 % 5, 17 / 5)
~~~
= 3 2 3.4
> 5 sta tre volte in 17 (15), con resto 2. La divisione normale produce sempre un float.
```

## Precedenza

Python segue l'ordine matematico abituale: prima `**`, poi `*`, `/`, `//`, `%`, poi `+` e `-`. Gli operatori con la stessa precedenza si valutano da sinistra a destra (tranne `**`, che va da destra a sinistra). Le parentesi hanno la priorità su tutto — e rendono evidente l'intenzione a chi legge.

```python
print(2 + 3 * 4)
print((2 + 3) * 4)
print(2 ** 3 ** 2)
print(-2 ** 2)
```

L'ultima riga sorprende molti: `**` lega più del meno unario, quindi `-2 ** 2` significa `-(2 ** 2)`, cioè `-4`.

## Assegnazione composta

Aggiornare una variabile con un operatore è così comune che Python ha una scorciatoia: `x += 1` significa `x = x + 1`. Lo stesso vale per `-=`, `*=`, `/=`, `//=`, `%=` e `**=`.

```python
balance = 100
balance -= 30
balance *= 2
print(balance)
```

## Confronti

Gli operatori di confronto producono booleani: `==` (uguale), `!=` (diverso), `<`, `<=`, `>`, `>=`. Python permette di **concatenarli**, e si leggono come in matematica:

```python
temperature = 22
print(18 <= temperature <= 26)
print(temperature != 22)
```

> [!MISTAKE] `=` contro `==`
> `=` assegna, `==` confronta. `if x = 5:` è un SyntaxError; intendevi `if x == 5:`.

## Operatori logici

`and`, `or` e `not` combinano booleani:

- `a and b` è vero solo se **entrambi** sono veri.
- `a or b` è vero se **almeno uno** è vero.
- `not a` inverte il valore.

```python
age = 19
has_ticket = True
print(age >= 18 and has_ticket)
print(age < 12 or age > 65)
print(not has_ticket)
```

Tra loro la precedenza è `not`, poi `and`, poi `or`. Python inoltre **cortocircuita**: in `a and b`, se `a` è falso, `b` non viene mai valutato. Così puoi proteggere controlli rischiosi: `count > 0 and total / count > 10` non divide mai per zero.

```quiz id=py-op-q2 type=single skill=py-operators
? Quanto vale `True or False and False`?
+ `True`
- `False`
> `and` lega più di `or`, quindi è `True or (False and False)` → `True or False` → `True`.
```

```quiz id=py-op-q3 type=fill skill=py-operators
? Completa in modo che l'espressione sia `True` esattamente quando `n` è un multiplo di 3: `n ___ 3 == 0`
= %
> Il resto della divisione per 3 di un multiplo di 3 è zero.
```

```quiz id=py-op-q4 type=predict skill=py-operators
? Che cosa stampa?
~~~
x = 10
x += 5
x //= 4
print(x, 2 + 3 * x ** 2)
~~~
= 3 29
> 10 + 5 = 15, poi 15 // 4 = 3. Poi `x ** 2` vale 9, per 3 fa 27, più 2 fa 29.
```

```exercise
py-ex-seconds
```

> [!SUMMARY]
> - `/` dà sempre un float; `//` e `%` danno quoziente e resto.
> - Precedenza: `**` > `* / // %` > `+ -`; usa le parentesi per chiarezza.
> - `x += 1` aggiorna una variabile sul posto.
> - I confronti danno booleani e si possono concatenare; combinali con `not`, `and`, `or` (che cortocircuitano).
