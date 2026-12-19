---
id: np-ex-pandas-report
title: Report di vendita con pandas
---
## Description
Lo standard input è un CSV con le colonne `date,product,quantity,price`. Usando pandas:

1. leggilo (`pd.read_csv(sys.stdin)`), aggiungi `revenue = quantity * price`;
2. ignora le righe con quantità negativa;
3. stampa, per ogni prodotto, `prodotto incasso unità` ordinati per incasso decrescente (incasso con 2 decimali);
4. infine stampa `best month: YYYY-MM` — il mese con l'incasso totale più alto.

## Objective
Leggere dati CSV, aggiungere colonne, filtrare, raggruppare e aggregare.

## Explanation
Filtrare prima di calcolare tiene le righe non valide fuori da ogni totale. L'aggregazione con nome (`revenue=("revenue", "sum")`) produce colonne con etichette chiare, e `idxmax` restituisce l'etichetta del valore più grande.

## Hints
1. Filtra con `df[df["quantity"] >= 0]` e aggiungi la colonna dell'incasso.
2. `df.groupby("product").agg(revenue=("revenue", "sum"), units=("quantity", "sum"))`.
3. Raggruppa per mese con `df["date"].str[:7]` e usa `idxmax()`.

## Test names
- Report
