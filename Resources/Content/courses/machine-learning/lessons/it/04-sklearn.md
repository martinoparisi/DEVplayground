## L'API di scikit-learn

scikit-learn implementa decine di algoritmi dietro un'unica interfaccia coerente: crei uno **stimatore**, fai `fit(X, y)` sui dati di addestramento, poi `predict(X)` o `score(X, y)`. Include anche piccoli dataset classici, come i fiori di iris.

```python runtime=python-data
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.metrics import accuracy_score, confusion_matrix

X, y = load_iris(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=0, stratify=y)

model = KNeighborsClassifier(n_neighbors=5)
model.fit(X_train, y_train)
predictions = model.predict(X_test)
print("test accuracy:", round(accuracy_score(y_test, predictions), 3))
print(confusion_matrix(y_test, predictions))
```

`random_state` rende riproducibile la divisione; `stratify=y` mantiene uguali le proporzioni delle classi in entrambi gli insiemi.

## Overfitting e underfitting

Un modello troppo semplice non riesce a cogliere lo schema (**underfitting**: scarso sia sui dati di addestramento sia su quelli di test). Un modello troppo flessibile memorizza il rumore (**overfitting**: eccellente sui dati di addestramento, peggiore su quelli nuovi). Un albero decisionale con profondità illimitata è il classico caso di overfitting:

```python runtime=python-data
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=1)
for depth in [1, 3, None]:
    tree = DecisionTreeClassifier(max_depth=depth, random_state=0).fit(X_train, y_train)
    print(f"max_depth={depth}: train {tree.score(X_train, y_train):.3f}  test {tree.score(X_test, y_test):.3f}")
```

## Pipeline e cross-validation

La pre-elaborazione (come lo scaling) va appresa solo dai dati di addestramento. Una **Pipeline** concatena i passi così `fit` li applica correttamente, e la **cross-validation** valuta su più divisioni addestramento/test per una stima più stabile:

```python runtime=python-data
from sklearn.datasets import load_wine
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True)
pipeline = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
scores = cross_val_score(pipeline, X, y, cv=5)
print("fold accuracies:", [round(s, 2) for s in scores])
print(f"mean {scores.mean():.3f} ± {scores.std():.3f}")
```

Usa la cross-validation per confrontare modelli e scegliere gli iperparametri (`GridSearchCV` automatizza la ricerca), e tocca il test set finale una sola volta alla fine.

```quiz id=ml-sk-q1 type=single skill=ml-sklearn
? Accuratezza in addestramento 1.00, accuratezza nel test 0.78. Che cosa sta succedendo?
+ Overfitting
- Underfitting
- Il test set è troppo grande
- Generalizzazione perfetta
> Un grande divario tra le prestazioni in addestramento e nel test segnala overfitting.
```

```quiz id=ml-sk-q2 type=single skill=ml-sklearn
? Perché mettere `StandardScaler` dentro una Pipeline invece di scalare tutti i dati prima della divisione?
+ Così lo scaler impara medie/varianze solo dai fold di addestramento, evitando che filtrino informazioni dai dati di test
- Le Pipeline rendono lo scaling più veloce
- StandardScaler non si può usare da solo
> Adattare la pre-elaborazione su tutti i dati fa filtrare nell'addestramento informazioni del test.
```

```exercise
ml-ex-sklearn-pipeline
```

> [!SUMMARY]
> - scikit-learn: `fit`, `predict`, `score`; dividi con `train_test_split(..., random_state, stratify)`.
> - Confronta i punteggi di addestramento e di test per diagnosticare under/overfitting.
> - Le Pipeline evitano le fughe di informazioni; la cross-validation dà stime stabili.
