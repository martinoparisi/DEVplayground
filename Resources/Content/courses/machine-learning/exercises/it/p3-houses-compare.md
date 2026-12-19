---
id: ml-proj-houses-3
title: "Prezzi delle case 3/3: confrontare i modelli"
---
## Description
Una sola divisione addestramento/test può essere fortunata. Confronta i modelli in modo equo:

- `compare(df)` valuta tre modelli con la **cross-validation a 5 fold** usando lo stesso `KFold(n_splits=5, shuffle=True, random_state=0)` e `scoring="neg_mean_absolute_error"`: una baseline `DummyRegressor(strategy="mean")` (chiamata `baseline`), `LinearRegression` (`linear`) e `RandomForestRegressor(n_estimators=200, random_state=0)` (`forest`). Restituisci un dict nome → MAE medio (un float positivo), ordinato dal migliore al peggiore.
- `coefficients(model)` restituisce un dict nome della feature → coefficiente arrotondato a 1 decimale per un modello lineare addestrato.

I test controllano la classifica e ciò che ha imparato il modello lineare.

## Objective
Confrontare modelli con la cross-validation e interpretare un modello lineare.

## Explanation
La cross-validation addestra e testa ogni modello cinque volte su fold diversi e fa la media dell'errore, così il confronto non dipende da una sola divisione; usare gli stessi fold per ogni modello lo mantiene equo. La baseline prevede sempre il prezzo medio — un modello è utile solo se la batte chiaramente. Qui i prezzi sono costruiti in modo quasi lineare, quindi vince il modello lineare e i suoi coefficienti sono leggibili: circa +2.2 k€ per m² e −1 k€ per anno di età.

## Hints
1. `-cross_val_score(model, X, y, cv=folds, scoring="neg_mean_absolute_error").mean()` è il MAE (scikit-learn massimizza i punteggi, da qui il meno).
2. Ordina con `dict(sorted(scores.items(), key=lambda item: item[1]))`.
3. `zip(model.feature_names_in_, model.coef_)` accoppia nomi e coefficienti.

## Test names
- Confronto dei modelli
- Che cosa ha imparato il modello
