## Perché NumPy

Le liste Python sono flessibili ma lente con i numeri: ogni elemento è un oggetto Python completo e ogni operazione passa dall'interprete. Un **array** NumPy memorizza numeri di un solo tipo in modo contiguo in memoria, e le operazioni girano in cicli C compilati — spesso da 10 a 100 volte più veloci. NumPy è la base di pandas, scikit-learn, PyTorch e della maggior parte del Python scientifico.

> [!NOTE] Pacchetti necessari
> Questi esempi richiedono NumPy, pandas e Matplotlib. Installali una volta in **Impostazioni › Runtime › Python + NumPy, pandas, Matplotlib, scikit-learn**: vanno nell'ambiente di Dev Playground, non nel Python di sistema.

```python runtime=python-data
import numpy as np

a = np.array([3, 1, 4, 1, 5, 9, 2, 6])
print(a, a.dtype, a.shape, a.ndim)

m = np.array([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
print(m.shape, m.dtype, m.size)

print(np.zeros((2, 3)))
print(np.arange(0, 1, 0.25))         # like range, with float steps
print(np.linspace(0, 1, 5))          # 5 evenly spaced values including both ends
print(np.full((2, 2), 7), np.eye(2))
```

- `shape` è una tupla con le dimensioni; `ndim` il numero di dimensioni; `size` il numero di elementi.
- `dtype` è il tipo degli elementi: `int64`, `float64`, `bool`, … Mescolare interi e float converte tutto in float.

## Cambiare forma

Gli stessi dati si possono vedere con una forma diversa, purché il numero di elementi corrisponda. `-1` significa «calcola tu questa dimensione»:

```python runtime=python-data
import numpy as np

flat = np.arange(12)
grid = flat.reshape(3, 4)
print(grid)
print(grid.reshape(2, -1).shape, grid.T.shape)     # .T transposes
print(grid.ravel()[:5])                            # back to 1-D
stacked = np.vstack([np.ones(3), np.zeros(3)])
print(stacked, np.concatenate([np.ones(2), np.arange(3)]))
```

## La velocità, misurata

```python runtime=python-data
import time
import numpy as np

values = list(range(1_000_000))
array = np.arange(1_000_000)

start = time.perf_counter()
squares = [v * v for v in values]
python_time = time.perf_counter() - start

start = time.perf_counter()
squares_np = array * array
numpy_time = time.perf_counter() - start

print("same result:", squares[-1] == squares_np[-1])
print("numpy is faster:", numpy_time < python_time)
```

```quiz id=np-arrays-q1 type=single skill=np-arrays
? Quanto vale `np.arange(12).reshape(3, -1).shape`?
+ `(3, 4)`
- `(3, 12)`
- `(4, 3)`
- Un errore: -1 non è ammesso
> 12 elementi su 3 righe lasciano 4 colonne.
```

```quiz id=np-arrays-q2 type=single skill=np-arrays
? `np.array([1, 2, 3.5]).dtype` è…
+ float64
- int64
- object
- misto
> Gli array hanno un solo dtype; i valori interi vengono convertiti in float.
```

```exercise
np-ex-stats
```

> [!SUMMARY]
> - Un ndarray contiene numeri dello stesso tipo in modo contiguo; le operazioni girano in cicli compilati veloci.
> - `shape`, `dtype`, `ndim`, `size` lo descrivono; `arange`, `linspace`, `zeros`, `ones`, `full`, `eye` lo creano.
> - `reshape` (con `-1`), `.T`, `ravel`, `vstack`, `concatenate` riorganizzano i dati.
