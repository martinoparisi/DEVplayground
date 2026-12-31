## pandas: tabelle con etichette

Un **DataFrame** di pandas è una tabella: colonne con nomi e tipi, righe con un indice. È costruito sugli array NumPy e aggiunge etichette, gestione dei valori mancanti, raggruppamenti e join — lo strumento per l'analisi dei dati in Python.

```python runtime=python-data
import pandas as pd

sales = pd.DataFrame({
    "date": pd.to_datetime(["2026-01-03", "2026-01-03", "2026-01-10", "2026-02-02", "2026-02-15", "2026-02-20"]),
    "product": ["mug", "pen", "mug", "lamp", "pen", "mug"],
    "quantity": [2, 10, 1, 1, 5, 3],
    "price": [9.9, 1.2, 9.9, 24.0, 1.2, 9.9],
})
sales["revenue"] = sales["quantity"] * sales["price"]       # vectorized new column

print(sales.head(3))
print(sales.dtypes["revenue"], len(sales), "rows")
print(sales[sales["product"] == "mug"][["date", "quantity"]])
print(sales.sort_values("revenue", ascending=False).iloc[0]["product"])
```

- `df["col"]` seleziona una colonna (una Series); `df[["a", "b"]]` più colonne.
- `df[mask]` filtra le righe con una Series di booleani; `.loc[righe, colonne]` seleziona per etichetta, `.iloc` per posizione.
- Le nuove colonne si calcolano con espressioni vettorizzate.

## Raggruppare e aggregare

```python runtime=python-data
import pandas as pd

sales = pd.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb"],
    "product": ["mug", "pen", "mug", "lamp", "pen", "mug"],
    "revenue": [19.8, 12.0, 9.9, 24.0, 6.0, 29.7],
})
per_product = sales.groupby("product")["revenue"].agg(["count", "sum"]).sort_values("sum", ascending=False)
print(per_product)
pivot = sales.pivot_table(index="product", columns="month", values="revenue", aggfunc="sum", fill_value=0)
print(pivot)
```

## Grafici con Matplotlib

Matplotlib disegna grafici. Qui i programmi non possono aprire finestre, quindi salva la figura come PNG: Dev Playground mostra sotto l'output le immagini che il programma scrive.

```python runtime=python-data
import matplotlib.pyplot as plt
import numpy as np

months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]
revenue = np.array([120, 135, 128, 160, 172, 190])

fig, ax = plt.subplots(figsize=(6, 3))
ax.bar(months, revenue, color="#0f766e")
ax.plot(months, np.convolve(revenue, np.ones(3) / 3, mode="same"), color="#f59e0b", label="3-month average")
ax.set_title("Revenue")
ax.set_ylabel("€ thousands")
ax.legend()
fig.tight_layout()
fig.savefig("revenue.png", dpi=110)
print("saved revenue.png")
```

```quiz id=np-pd-q1 type=single skill=np-pandas
? Quale espressione dà l'incasso totale per prodotto?
+ `df.groupby("product")["revenue"].sum()`
- `df.sum("product")`
- `df["product"].sum()["revenue"]`
- `df.pivot("revenue")`
> Raggruppa per chiave, seleziona la colonna, aggrega.
```

```quiz id=np-pd-q2 type=truefalse skill=np-pandas
? `df[df["price"] > 10]` restituisce un nuovo DataFrame con solo le righe il cui prezzo supera 10.
= true
> Una Series di booleani usata come filtro sulle righe.
```

```exercise
np-ex-pandas-report
```

> [!SUMMARY]
> - I DataFrame sono tabelle con etichette: seleziona colonne, filtra righe con le maschere, aggiungi colonne vettorizzate.
> - `groupby(...).agg(...)` e `pivot_table` riassumono i dati.
> - I grafici Matplotlib si salvano con `savefig`; qui il PNG compare sotto l'output.
