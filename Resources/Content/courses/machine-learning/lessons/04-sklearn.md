## The scikit-learn API

scikit-learn implements dozens of algorithms behind one consistent interface: create an **estimator**, `fit(X, y)` on training data, then `predict(X)` or `score(X, y)`. It also bundles small classic datasets, like the iris flowers.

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

`random_state` makes the split reproducible; `stratify=y` keeps class proportions equal in both sets.

## Overfitting and underfitting

A model that's too simple can't capture the pattern (**underfitting**: poor on both training and test data). A model that's too flexible memorises noise (**overfitting**: excellent on training data, worse on new data). A decision tree with unlimited depth is the classic overfitter:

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

## Pipelines and cross-validation

Preprocessing (like scaling) must be learned from the training data only. A **Pipeline** chains steps so `fit` applies them correctly, and **cross-validation** evaluates on several train/test splits for a more stable estimate:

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

Use cross-validation to compare models and choose hyper-parameters (`GridSearchCV` automates the search), and touch the final test set only once at the end.

```quiz id=ml-sk-q1 type=single skill=ml-sklearn
? Training accuracy 1.00, test accuracy 0.78. What is happening?
+ Overfitting
- Underfitting
- The test set is too large
- Perfect generalisation
> A big gap between training and test performance signals overfitting.
```

```quiz id=ml-sk-q2 type=single skill=ml-sklearn
? Why put `StandardScaler` inside a Pipeline instead of scaling all data before splitting?
+ So the scaler learns its means/variances from training folds only, avoiding information leaking from test data
- Pipelines make scaling faster
- StandardScaler cannot be used alone
> Fitting preprocessing on all data leaks test information into training.
```

```exercise
ml-ex-sklearn-pipeline
```

> [!SUMMARY]
> - scikit-learn: `fit`, `predict`, `score`; split with `train_test_split(..., random_state, stratify)`.
> - Compare training and test scores to diagnose under/overfitting.
> - Pipelines prevent leakage; cross-validation gives stable estimates.
