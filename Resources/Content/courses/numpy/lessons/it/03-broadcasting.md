## Pensare ad array interi

L'aritmetica tra array funziona elemento per elemento, e così pure funzioni come `np.sqrt`, `np.exp` o `np.round`. Scrivere `prices * quantities` invece di un ciclo si chiama **vettorizzazione**: più breve, più chiaro e molto più veloce.

```python runtime=python-data
import numpy as np

prices = np.array([9.9, 24.0, 3.2])
quantities = np.array([2, 1, 10])
line_totals = prices * quantities
print(line_totals, line_totals.sum(), np.round(line_totals * 1.22, 2))
print(np.sqrt([4, 9, 16]), np.maximum([1, 5, 3], 2))
```

## Broadcasting

Array di forme diverse si possono comunque combinare quando le loro forme sono **compatibili**: confrontando dall'ultima dimensione, le dimensioni devono essere uguali o valere 1. Una dimensione di valore 1 (o mancante) viene allungata per corrispondere.

| Forme | Risultato |
|--------|--------|
| `(3,)` e uno scalare | `(3,)` |
| `(4, 3)` e `(3,)` | `(4, 3)` — la riga viene ripetuta per ogni riga |
| `(4, 3)` e `(4, 1)` | `(4, 3)` — la colonna viene ripetuta per ogni colonna |
| `(4, 3)` e `(4,)` | errore: 3 contro 4 |

```python runtime=python-data
import numpy as np

# rows = students, columns = exams
scores = np.array([[70, 80, 90],
                   [60, 65, 70],
                   [85, 95, 100]], dtype=float)

exam_means = scores.mean(axis=0)              # one mean per column (exam)
centered = scores - exam_means                # (3,3) - (3,) broadcasts across rows
student_max = scores.max(axis=1, keepdims=True)   # (3,1) column vector
relative = scores / student_max               # each row divided by its own maximum
print(exam_means)
print(centered)
print(np.round(relative, 2))
```

## Assi

Le aggregazioni (`sum`, `mean`, `min`, `max`, `std`, `argmax`) accettano un `axis`: `axis=0` comprime le righe (un risultato per colonna), `axis=1` comprime le colonne (un risultato per riga). `keepdims=True` mantiene la dimensione compressa con valore 1, che è esattamente ciò che serve per rifare il broadcasting del risultato.

## Un classico: la normalizzazione

Scalare ogni feature (colonna) a media 0 e deviazione standard 1 è un passo standard prima del machine learning:

```python runtime=python-data
import numpy as np

data = np.array([[180, 75], [165, 60], [172, 68], [190, 90]], dtype=float)  # height, weight
z = (data - data.mean(axis=0)) / data.std(axis=0)
print(np.round(z, 2))
print(np.round(z.mean(axis=0), 6), np.round(z.std(axis=0), 6))
```

```quiz id=np-bc-q1 type=single skill=np-broadcasting
? Quale coppia di forme fa broadcasting?
+ `(5, 3)` e `(1, 3)`
- `(5, 3)` e `(5,)`
- `(2, 4)` e `(4, 2)`
- `(3,)` e `(4,)`
> Confrontate da destra: 3 con 3 e 5 con 1 sono compatibili.
```

```quiz id=np-bc-q2 type=single skill=np-broadcasting
? `m` ha forma (100, 4). Che forma ha `m.mean(axis=0)`?
+ `(4,)`
- `(100,)`
- `(100, 4)`
- `()`
> axis=0 comprime le 100 righe, lasciando una media per colonna.
```

```exercise
np-ex-normalize
```

> [!SUMMARY]
> - Operazioni e ufunc si applicano elemento per elemento: vettorizza invece di ciclare.
> - Il broadcasting allunga le dimensioni di valore 1; le forme si confrontano da destra.
> - `axis=0` aggrega per colonna, `axis=1` per riga; `keepdims=True` aiuta a rifare il broadcasting.
