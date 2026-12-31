---
id: ml-proj-houses-2
title: "House prices 2/3: training and evaluating"
kind: project
difficulty: intermediate
runtime: python-data
project: ml-proj-houses
skills: ml-project, ml-regression, ml-evaluation
---
## Description
Train a first model:

- `split(df)` separates the features `X` (every column except `price_k`) from the target `y`, then returns `train_test_split(X, y, test_size=0.25, random_state=0)`;
- `train(X, y)` returns a fitted `LinearRegression`;
- `evaluate(model, X, y)` returns `(MAE, R²)` as Python floats, rounded to 1 and 3 decimals;
- `predict_price(model, area_m2, rooms, age_years, district)` predicts one house, rounded to the nearest thousand euros — build a one-row DataFrame with exactly the columns the model was trained on (`model.feature_names_in_`).

## Objective
Train a regression model and evaluate it on unseen data.

## Starter
```python file=main.py
import pandas as pd


def load(path):
    return pd.read_csv(path)


def clean(df):
    df = df.dropna(subset=["price_k"])
    df = df[df["area_m2"] > 0].copy()
    df["district"] = df["district"].str.strip().str.upper()
    df["rooms"] = df["rooms"].fillna(df["rooms"].median()).astype(int)
    return pd.get_dummies(df, columns=["district"], dtype=int)
```
```text file=houses.csv
area_m2,rooms,age_years,district,price_k
76,3,25,A,275.6
44,2,6,B,174.0
42,2,13,C,128.6
90,3,15,A,297.2
89,2,36,B,
63,2,37,C,178.4
108,4,3,A,380.4
40,,8,B,161.5
53,2,36,C,139.2
139,5,6,A,438.9
116,4,6,B,346.6
43,2,39,C,112.4
0,4,49,A,348.5
109,5,23,B,317.2
136,4,49,C,315.8
108,4,31, b,352.2
128,4,38,B,356.0
50,2,10,C,169.7
54,3,26,A,210.2
120,4,35,B,
139,5,44,C,337.8
98,4,29,A,308.8
46,,30,B,166.5
43,1,44,C,103.0
108,5,52,A,328.4
126,4,42,B,329.2
94,3,39,C,224.8
42,1,18,A,178.9
66,2,58,a ,188.5
45,1,25,C,131.5
52,2,55,A,187.2
125,4,22,B,355.2
83,4,9,C,235.7
54,1,14,A,204.2
110,3,18,B,298.9
88,,39,C,225.7
51,2,32,A,217.8
118,4,3,B,350.8
134,6,43,C,349.6
85,3,25,A,278.1
116,4,12,B,326.8
61,2,7,c,183.0
41,1,36,A,161.2
47,2,39,B,140.4
61,2,9,C,190.0
79,3,30,A,261.6
97,4,29,B,284.0
74,2,6,C,223.5
```

## Solution
```python file=main.py
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error, r2_score
from sklearn.model_selection import train_test_split


def load(path):
    return pd.read_csv(path)


def clean(df):
    df = df.dropna(subset=["price_k"])
    df = df[df["area_m2"] > 0].copy()
    df["district"] = df["district"].str.strip().str.upper()
    df["rooms"] = df["rooms"].fillna(df["rooms"].median()).astype(int)
    return pd.get_dummies(df, columns=["district"], dtype=int)


def split(df):
    X = df.drop(columns=["price_k"])
    y = df["price_k"]
    return train_test_split(X, y, test_size=0.25, random_state=0)


def train(X, y):
    return LinearRegression().fit(X, y)


def evaluate(model, X, y):
    predicted = model.predict(X)
    return round(float(mean_absolute_error(y, predicted)), 1), round(float(r2_score(y, predicted)), 3)


def predict_price(model, area_m2, rooms, age_years, district):
    row = {"area_m2": area_m2, "rooms": rooms, "age_years": age_years}
    for name in model.feature_names_in_:
        if name.startswith("district_"):
            row[name] = int(name == "district_" + district)
    features = pd.DataFrame([row])[model.feature_names_in_]
    return round(float(model.predict(features)[0]))
```
```text file=houses.csv
area_m2,rooms,age_years,district,price_k
76,3,25,A,275.6
44,2,6,B,174.0
42,2,13,C,128.6
90,3,15,A,297.2
89,2,36,B,
63,2,37,C,178.4
108,4,3,A,380.4
40,,8,B,161.5
53,2,36,C,139.2
139,5,6,A,438.9
116,4,6,B,346.6
43,2,39,C,112.4
0,4,49,A,348.5
109,5,23,B,317.2
136,4,49,C,315.8
108,4,31, b,352.2
128,4,38,B,356.0
50,2,10,C,169.7
54,3,26,A,210.2
120,4,35,B,
139,5,44,C,337.8
98,4,29,A,308.8
46,,30,B,166.5
43,1,44,C,103.0
108,5,52,A,328.4
126,4,42,B,329.2
94,3,39,C,224.8
42,1,18,A,178.9
66,2,58,a ,188.5
45,1,25,C,131.5
52,2,55,A,187.2
125,4,22,B,355.2
83,4,9,C,235.7
54,1,14,A,204.2
110,3,18,B,298.9
88,,39,C,225.7
51,2,32,A,217.8
118,4,3,B,350.8
134,6,43,C,349.6
85,3,25,A,278.1
116,4,12,B,326.8
61,2,7,c,183.0
41,1,36,A,161.2
47,2,39,B,140.4
61,2,9,C,190.0
79,3,30,A,261.6
97,4,29,B,284.0
74,2,6,C,223.5
```

## Explanation
The test set plays the role of future houses: the model never sees it during training, so its error there estimates real-world performance. MAE is in the same unit as the price (thousands of euros); R² says how much of the variation the model explains. `feature_names_in_` makes the prediction robust to column order.

## Hints
1. `X = df.drop(columns=["price_k"])`, `y = df["price_k"]`.
2. `LinearRegression().fit(X, y)` returns the fitted model.
3. For one house: a dict with the numeric fields plus `district_X` = 1 for its district and 0 for the others, then `pd.DataFrame([row])[model.feature_names_in_]`.

## Tests
```test name="Split and evaluate"
@@append
df = clean(load("houses.csv"))
X_train, X_test, y_train, y_test = split(df)
model = train(X_train, y_train)
print(len(X_train), len(X_test), "price_k" in X_train.columns)
print(evaluate(model, X_test, y_test))
@@expect
33 12 False
(10.4, 0.975)
```
```test name="Predict one house"
@@append
X_train, X_test, y_train, y_test = split(clean(load("houses.csv")))
model = train(X_train, y_train)
print(predict_price(model, 80, 3, 10, "B"), predict_price(model, 80, 3, 10, "A"))
@@expect
261 290
```
