---
id: ml-proj-houses-1
title: "House prices 1/3: cleaning the data"
kind: project
difficulty: intermediate
runtime: python-data
project: ml-proj-houses
skills: ml-project, ml-basics
---
## Description
`houses.csv` has 48 sales: area in m², rooms, age in years, district (`A`, `B`, `C`) and price in thousands of euros. Like most real data it is messy. Write `clean(df)` that returns a **new** DataFrame (the original must not change):

1. drop the rows without a price;
2. drop the rows whose area is not positive (a data-entry error);
3. normalise the district labels: strip spaces and use upper case (` b` → `B`);
4. fill missing `rooms` with the median of the remaining rows, as integers;
5. one-hot encode `district` into the integer columns `district_A`, `district_B`, `district_C`.

The tests print the shape, the columns and the mean price of the cleaned data.

## Objective
Turn raw tabular data into clean numeric features.

## Starter
```python file=main.py
import pandas as pd


def load(path):
    return pd.read_csv(path)


def clean(df):
    # Return a cleaned copy of df (see the description).
    return df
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

## Explanation
Order matters: rows that are unusable are dropped first, so the median used for `rooms` comes from valid sales only. `.copy()` makes the following assignments safe and leaves the caller's DataFrame untouched. Models need numbers, so `get_dummies` turns each district into a 0/1 column.

## Hints
1. `df.dropna(subset=["price_k"])`, then `df[df["area_m2"] > 0].copy()`.
2. `df["district"].str.strip().str.upper()`.
3. `df["rooms"].fillna(df["rooms"].median()).astype(int)` and `pd.get_dummies(df, columns=["district"], dtype=int)`.

## Tests
```test name="Clean data"
@@append
df = clean(load("houses.csv"))
print(df.shape)
print(list(df.columns))
print(round(df["price_k"].mean(), 1), df["rooms"].dtype, df["rooms"].isna().sum())
@@expect
(45, 7)
['area_m2', 'rooms', 'age_years', 'price_k', 'district_A', 'district_B', 'district_C']
247.2 int64 0
```
```test name="The original is untouched" hidden
@@append
raw = load("houses.csv")
clean(raw)
print(raw.shape, repr(raw["district"][15]))
@@expect
(48, 5) ' b'
```
