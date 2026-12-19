## Learning a function from examples

In **supervised learning** you have examples where the right answer is known: each example has **features** (inputs, e.g. a flower's petal length and width) and a **label** (the output, e.g. its species). A learning algorithm builds a **model** from these examples that predicts labels for new inputs.

- **Classification**: the label is a category (spam / not spam, species).
- **Regression**: the label is a number (house price, temperature).

## Train and test

A model that memorises its training examples can look perfect while being useless on new data. So we hold back part of the data as a **test set**, train on the rest, and measure on the test set only:

```python
import random

random.seed(7)
data = [(x, "big" if x > 50 else "small") for x in random.sample(range(100), 20)]
random.shuffle(data)
split = int(len(data) * 0.75)
train, test = data[:split], data[split:]
print(len(train), "training examples,", len(test), "test examples")
print("first training example:", train[0])
```

## k-nearest neighbours

The simplest classifier: to label a new point, find the **k** training examples closest to it and take a majority vote. No training phase at all — the data *is* the model.

```python
import math
from collections import Counter

# (petal length, petal width) → species
train = [((1.4, 0.2), "setosa"), ((1.3, 0.2), "setosa"), ((1.5, 0.3), "setosa"),
         ((4.5, 1.5), "versicolor"), ((4.1, 1.3), "versicolor"), ((4.7, 1.4), "versicolor"),
         ((6.0, 2.5), "virginica"), ((5.8, 2.2), "virginica"), ((5.1, 1.9), "virginica")]

def distance(a, b):
    return math.dist(a, b)              # Euclidean distance

def knn_predict(point, k=3):
    nearest = sorted(train, key=lambda example: distance(point, example[0]))[:k]
    votes = Counter(label for _, label in nearest)
    return votes.most_common(1)[0][0]

for flower in [(1.6, 0.4), (4.4, 1.4), (5.5, 2.0), (4.9, 1.7)]:
    print(flower, "→", knn_predict(flower))
```

kNN shows the core ideas: a notion of **similarity**, a hyper-parameter (`k`) you choose, and predictions based on data. Its weaknesses: slow with millions of examples, and sensitive to feature **scale** — if one feature is in centimetres and another in kilometres, distances are dominated by the first. That's why features are usually normalised.

```quiz id=ml-basics-q1 type=single skill=ml-basics
? Predicting tomorrow's temperature in °C is…
+ a regression problem
- a classification problem
- unsupervised learning
- not a machine learning problem
> The label is a continuous number.
```

```quiz id=ml-basics-q2 type=truefalse skill=ml-basics
? Measuring accuracy on the training examples gives a reliable estimate of how a model will do on new data.
= false
> Models can memorise training data; only unseen (test) data gives an honest estimate.
```

```exercise
ml-ex-knn
```

> [!SUMMARY]
> - Supervised learning maps features to labels using labelled examples.
> - Always evaluate on data held out from training.
> - kNN predicts by majority vote among the k closest training points; scale features first.
