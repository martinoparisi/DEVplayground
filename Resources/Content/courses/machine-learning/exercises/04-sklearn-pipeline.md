---
id: ml-ex-sklearn-pipeline
title: Choose k with cross-validation
kind: write
difficulty: intermediate
runtime: python-data
lesson: ml-sklearn
skills: ml-sklearn
---
## Description
Using scikit-learn and the bundled wine dataset (`load_wine`):

1. split with `train_test_split(X, y, test_size=0.25, random_state=42, stratify=y)`;
2. for each `k` in `[1, 3, 5, 7, 9]`, build a pipeline `StandardScaler` → `KNeighborsClassifier(n_neighbors=k)` and compute the mean 5-fold cross-validation accuracy **on the training set only**;
3. print one line per k, e.g. `k=3 cv=0.962` (3 decimals);
4. pick the best k (the smallest one on ties), fit it on the whole training set and print `best k=… test=…` with the test accuracy (3 decimals).

## Objective
Use pipelines and cross-validation to select a hyper-parameter without touching the test set.

## Starter
```python
from sklearn.datasets import load_wine
from sklearn.neighbors import KNeighborsClassifier

X, y = load_wine(return_X_y=True)
model = KNeighborsClassifier(n_neighbors=5).fit(X, y)
print("accuracy", model.score(X, y))
```

## Solution
```python
from sklearn.datasets import load_wine
from sklearn.model_selection import cross_val_score, train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42, stratify=y)

results = {}
for k in [1, 3, 5, 7, 9]:
    pipeline = make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=k))
    results[k] = cross_val_score(pipeline, X_train, y_train, cv=5).mean()
    print(f"k={k} cv={results[k]:.3f}")

best_k = max(results, key=lambda k: (round(results[k], 10), -k))
final = make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=best_k)).fit(X_train, y_train)
print(f"best k={best_k} test={final.score(X_test, y_test):.3f}")
```

## Explanation
Cross-validation on the training set estimates each k's quality; the test set is used once, at the very end, for an unbiased final number. Scaling inside the pipeline matters a lot for kNN because wine features have very different ranges.

## Hints
1. `make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=k))`.
2. `cross_val_score(pipeline, X_train, y_train, cv=5).mean()`.
3. Choose the best mean (smallest k on ties), refit on the training set, then score on the test set.

## Tests
```test name="Model selection"
@@expect
k=1 cv=0.954
k=3 cv=0.962
k=5 cv=0.955
k=7 cv=0.962
k=9 cv=0.962
best k=7 test=0.978
```
