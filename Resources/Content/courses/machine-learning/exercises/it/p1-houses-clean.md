---
id: ml-proj-houses-1
title: "Prezzi delle case 1/3: pulire i dati"
---
## Description
`houses.csv` contiene 48 vendite: superficie in m², stanze, età in anni, quartiere (`A`, `B`, `C`) e prezzo in migliaia di euro. Come la maggior parte dei dati reali è disordinato. Scrivi `clean(df)` che restituisca un **nuovo** DataFrame (l'originale non deve cambiare):

1. elimina le righe senza prezzo;
2. elimina le righe la cui superficie non è positiva (un errore di inserimento);
3. normalizza le etichette dei quartieri: togli gli spazi e usa il maiuscolo (` b` → `B`);
4. riempi le `rooms` mancanti con la mediana delle righe rimanenti, come interi;
5. codifica one-hot `district` nelle colonne intere `district_A`, `district_B`, `district_C`.

I test stampano la forma, le colonne e il prezzo medio dei dati puliti.

## Objective
Trasformare dati tabellari grezzi in feature numeriche pulite.

## Explanation
L'ordine conta: le righe inutilizzabili vengono eliminate per prime, così la mediana usata per `rooms` viene solo da vendite valide. `.copy()` rende sicure le assegnazioni successive e lascia intatto il DataFrame di chi chiama. I modelli hanno bisogno di numeri, quindi `get_dummies` trasforma ogni quartiere in una colonna 0/1.

## Hints
1. `df.dropna(subset=["price_k"])`, poi `df[df["area_m2"] > 0].copy()`.
2. `df["district"].str.strip().str.upper()`.
3. `df["rooms"].fillna(df["rooms"].median()).astype(int)` e `pd.get_dummies(df, columns=["district"], dtype=int)`.

## Test names
- Dati puliti
- L'originale è intatto
