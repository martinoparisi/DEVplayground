---
id: ml-ex-sklearn-pipeline
title: Scegliere k con la cross-validation
---
## Description
Usando scikit-learn e il dataset wine incluso (`load_wine`):

1. dividi con `train_test_split(X, y, test_size=0.25, random_state=42, stratify=y)`;
2. per ogni `k` in `[1, 3, 5, 7, 9]`, costruisci una pipeline `StandardScaler` → `KNeighborsClassifier(n_neighbors=k)` e calcola l'accuratezza media della cross-validation a 5 fold **solo sull'insieme di addestramento**;
3. stampa una riga per k, per esempio `k=3 cv=0.962` (3 decimali);
4. scegli il k migliore (il più piccolo in caso di parità), addestralo sull'intero insieme di addestramento e stampa `best k=… test=…` con l'accuratezza sul test (3 decimali).

## Objective
Usare pipeline e cross-validation per scegliere un iperparametro senza toccare il test set.

## Explanation
La cross-validation sull'insieme di addestramento stima la qualità di ogni k; il test set viene usato una volta sola, alla fine, per un numero finale non distorto. Lo scaling dentro la pipeline conta molto per kNN perché le feature del dataset wine hanno intervalli molto diversi.

## Hints
1. `make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=k))`.
2. `cross_val_score(pipeline, X_train, y_train, cv=5).mean()`.
3. Scegli la media migliore (il k più piccolo in caso di parità), riaddestra sull'insieme di addestramento, poi valuta sul test set.

## Test names
- Selezione del modello
