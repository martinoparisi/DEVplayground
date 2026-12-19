---
id: ml-proj-houses-2
title: "Prezzi delle case 2/3: addestrare e valutare"
---
## Description
Addestra un primo modello:

- `split(df)` separa le feature `X` (ogni colonna tranne `price_k`) dal target `y`, poi restituisce `train_test_split(X, y, test_size=0.25, random_state=0)`;
- `train(X, y)` restituisce una `LinearRegression` addestrata;
- `evaluate(model, X, y)` restituisce `(MAE, R²)` come float Python, arrotondati a 1 e 3 decimali;
- `predict_price(model, area_m2, rooms, age_years, district)` prevede il prezzo di una casa, arrotondato al migliaio di euro più vicino — costruisci un DataFrame di una riga con esattamente le colonne su cui è stato addestrato il modello (`model.feature_names_in_`).

## Objective
Addestrare un modello di regressione e valutarlo su dati mai visti.

## Explanation
Il test set fa la parte delle case future: il modello non lo vede mai durante l'addestramento, quindi l'errore su di esso stima le prestazioni nel mondo reale. Il MAE è nella stessa unità del prezzo (migliaia di euro); R² dice quanta parte della variazione spiega il modello. `feature_names_in_` rende la previsione robusta all'ordine delle colonne.

## Hints
1. `X = df.drop(columns=["price_k"])`, `y = df["price_k"]`.
2. `LinearRegression().fit(X, y)` restituisce il modello addestrato.
3. Per una casa: un dict con i campi numerici più `district_X` = 1 per il suo quartiere e 0 per gli altri, poi `pd.DataFrame([row])[model.feature_names_in_]`.

## Test names
- Divisione e valutazione
- Prevedere una casa
