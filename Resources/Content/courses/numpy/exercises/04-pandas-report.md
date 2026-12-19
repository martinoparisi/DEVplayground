---
id: np-ex-pandas-report
title: Sales report with pandas
kind: write
difficulty: intermediate
runtime: python-data
lesson: np-pandas
skills: np-pandas
---
## Description
Standard input is a CSV with columns `date,product,quantity,price`. Using pandas:

1. read it (`pd.read_csv(sys.stdin)`), add `revenue = quantity * price`;
2. ignore rows with a negative quantity;
3. print, for each product, `product revenue units` sorted by revenue descending (revenue with 2 decimals);
4. finally print `best month: YYYY-MM` — the month with the highest total revenue.

## Objective
Read CSV data, add columns, filter, group and aggregate.

## Starter
```python
import sys
import pandas as pd

df = pd.read_csv(sys.stdin)
print(df.head())
```

## Solution
```python
import sys
import pandas as pd

df = pd.read_csv(sys.stdin)
df = df[df["quantity"] >= 0].copy()
df["revenue"] = df["quantity"] * df["price"]
summary = df.groupby("product").agg(revenue=("revenue", "sum"), units=("quantity", "sum")).sort_values("revenue", ascending=False)
for product, row in summary.iterrows():
    print(f"{product} {row['revenue']:.2f} {int(row['units'])}")
months = df.groupby(df["date"].str[:7])["revenue"].sum()
print(f"best month: {months.idxmax()}")
```

## Explanation
Filtering before computing keeps invalid rows out of every total. Named aggregation (`revenue=("revenue", "sum")`) produces clearly labelled columns, and `idxmax` returns the label of the largest value.

## Hints
1. Filter with `df[df["quantity"] >= 0]` and add the revenue column.
2. `df.groupby("product").agg(revenue=("revenue", "sum"), units=("quantity", "sum"))`.
3. Group by the month with `df["date"].str[:7]` and use `idxmax()`.

## Tests
```test name="Report"
@@stdin
date,product,quantity,price
2026-01-03,mug,2,9.90
2026-01-03,pen,10,1.20
2026-01-10,mug,1,9.90
2026-02-02,lamp,1,24.00
2026-02-15,pen,-5,1.20
2026-02-20,mug,3,9.90
@@expect
mug 59.40 6
lamp 24.00 1
pen 12.00 10
best month: 2026-02
```
