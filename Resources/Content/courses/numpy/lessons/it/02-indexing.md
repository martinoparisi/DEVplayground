## Slicing su più dimensioni

Ogni dimensione riceve la propria slice `start:stop:step`, separate da virgole: `m[righe, colonne]`.

```python runtime=python-data
import numpy as np

m = np.arange(1, 21).reshape(4, 5)
print(m)
print(m[0])          # first row
print(m[:, 0])       # first column
print(m[1:3, 2:])    # rows 1–2, columns 2 to the end
print(m[::2, ::2])   # every other row and column
print(m[-1, -1])     # last element
```

## Maschere booleane

Confrontare un array produce un array di booleani — una **maschera** — che può selezionare elementi. Combina le condizioni con `&` (e), `|` (o) e `~` (non), con le parentesi:

```python runtime=python-data
import numpy as np

temps = np.array([12.5, 18.0, 25.3, 31.2, 8.7, 22.1, 29.9])
hot = temps > 25
print(hot)
print(temps[hot], hot.sum(), "hot days")          # True counts as 1
print(temps[(temps > 10) & (temps < 25)])
print(np.where(temps > 25, "hot", "ok"))          # choose per element
clipped = temps.copy()
clipped[clipped > 30] = 30                        # assign through a mask
print(clipped)
```

## Fancy indexing

Un array di indici sceglie quelle posizioni, in quell'ordine:

```python runtime=python-data
import numpy as np

names = np.array(["ada", "bob", "cy", "dee"])
scores = np.array([88, 72, 95, 60])
order = np.argsort(scores)[::-1]          # indexes that sort descending
print(names[order], scores[order])
print(names[[0, 2]])
```

## Viste e copie

Le slice di base sono **viste**: condividono la memoria con l'originale, quindi modificare una slice modifica l'array. Le maschere e il fancy indexing restituiscono **copie**. Chiama `.copy()` quando ti serve un array indipendente.

```python runtime=python-data
import numpy as np

a = np.arange(6)
view = a[1:4]
view[0] = 99
copy = a[a > 3]
copy[0] = -1
print(a, view, copy)
```

```quiz id=np-idx-q1 type=single skill=np-indexing
? `m` è un array 4×5. Quanto vale `m[:, 1:3].shape`?
+ `(4, 2)`
- `(2, 5)`
- `(4, 3)`
- `(3, 2)`
> Tutte le righe, colonne 1 e 2.
```

```quiz id=np-idx-q2 type=multiple skill=np-indexing
? Quali espressioni selezionano i valori di `a` tra 10 e 20 (estremi inclusi)?
+ `a[(a >= 10) & (a <= 20)]`
+ `a[np.logical_and(a >= 10, a <= 20)]`
- `a[a >= 10 and a <= 20]`
- `a[10:20]`
> La logica elemento per elemento richiede & (o np.logical_and); `and` non funziona sugli array, e a[10:20] fa una slice per posizione.
```

```exercise
np-ex-grades
```

> [!SUMMARY]
> - `m[righe, colonne]` fa la slice di ogni dimensione; le slice sono viste.
> - Le maschere booleane filtrano e assegnano; combinale con `&`, `|`, `~` e le parentesi; `np.where` sceglie elemento per elemento.
> - Il fancy indexing (`a[[0, 2]]`, `argsort`) restituisce copie.
