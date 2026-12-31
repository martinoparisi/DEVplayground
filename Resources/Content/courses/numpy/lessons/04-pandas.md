## pandas: tables with labels

A pandas **DataFrame** is a table: columns with names and types, rows with an index. It's built on NumPy arrays and adds labels, missing-value handling, grouping and joins — the tool for data analysis in Python.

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

- `df["col"]` selects a column (a Series); `df[["a", "b"]]` several.
- `df[mask]` filters rows with a boolean Series; `.loc[rows, cols]` selects by labels, `.iloc` by position.
- New columns are computed with vectorized expressions.

## Grouping and aggregating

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

## Charts with Matplotlib

Matplotlib draws charts. Programs here can't open windows, so save the figure as a PNG: Dev Playground shows images your program writes below the output.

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
? Which expression gives the total revenue per product?
+ `df.groupby("product")["revenue"].sum()`
- `df.sum("product")`
- `df["product"].sum()["revenue"]`
- `df.pivot("revenue")`
> Group by the key, select the column, aggregate.
```

```quiz id=np-pd-q2 type=truefalse skill=np-pandas
? `df[df["price"] > 10]` returns a new DataFrame with only the rows whose price exceeds 10.
= true
> A boolean Series used as a row filter.
```

```exercise
np-ex-pandas-report
```

> [!SUMMARY]
> - DataFrames are labelled tables: select columns, filter rows with masks, add vectorized columns.
> - `groupby(...).agg(...)` and `pivot_table` summarise data.
> - Matplotlib charts are saved with `savefig`; here the PNG appears under the output.
