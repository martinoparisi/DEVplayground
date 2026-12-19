## A model with parameters

Linear regression predicts a number as a weighted sum: `ŷ = w·x + b`. Training means finding the `w` and `b` that make predictions closest to the true values. "Closest" is defined by a **loss function**, typically the **mean squared error**:

`MSE = mean((ŷ - y)²)`

## Gradient descent

The loss is a function of the parameters. Its **gradient** (partial derivatives) points in the direction where the loss grows fastest, so we take small steps the other way:

```
w ← w − learning_rate · ∂MSE/∂w      with ∂MSE/∂w = 2·mean((ŷ − y)·x)
b ← b − learning_rate · ∂MSE/∂b      with ∂MSE/∂b = 2·mean(ŷ − y)
```

Repeat until the loss stops improving. This one idea — compute a loss, follow its gradient downhill — trains everything from linear models to large neural networks.

```python
# House size (m²) → price (k€). True relation used to generate the data: price = 3·size + 20 (+ noise)
sizes = [50, 60, 75, 80, 95, 110, 120]
prices = [172, 199, 248, 262, 301, 352, 378]

xs = [s / 100 for s in sizes]           # scale the feature so a single learning rate works
w, b, lr = 0.0, 0.0, 0.5

def mse(w, b):
    return sum((w * x + b - y) ** 2 for x, y in zip(xs, prices)) / len(xs)

for step in range(2001):
    errors = [w * x + b - y for x, y in zip(xs, prices)]
    grad_w = 2 * sum(e * x for e, x in zip(errors, xs)) / len(xs)
    grad_b = 2 * sum(errors) / len(xs)
    w -= lr * grad_w
    b -= lr * grad_b
    if step in (0, 10, 100, 2000):
        print(f"step {step:4d}  loss {mse(w, b):10.2f}")

print(f"price ≈ {w / 100:.2f} · size + {b:.1f}")
print(f"prediction for 100 m²: {w * 1.0 + b:.0f} k€")
```

## The learning rate

- Too small: training crawls.
- Too large: the steps overshoot the minimum and the loss **explodes**.

Scaling features (here sizes divided by 100) lets one learning rate suit all parameters. With NumPy the same algorithm is a few vectorized lines, and libraries also offer a closed-form solution for linear regression (least squares) — but gradient descent is what generalises to models with millions of parameters.

```quiz id=ml-reg-q1 type=single skill=ml-regression
? During training the loss grows larger at every step and becomes `inf`. What is the most likely cause?
+ The learning rate is too large
- The learning rate is too small
- There is too much training data
- The model has too few parameters
> Overshooting makes the updates diverge.
```

```quiz id=ml-reg-q2 type=single skill=ml-regression
? For MSE with ŷ = w·x + b, what is ∂MSE/∂b?
+ 2·mean(ŷ − y)
- 2·mean((ŷ − y)·x)
- mean(y)
- 0
> b's coefficient is 1, so the derivative is twice the mean error.
```

```exercise
ml-ex-gradient-descent
```

> [!SUMMARY]
> - A model has parameters; a loss (e.g. MSE) measures its error.
> - Gradient descent updates parameters against the gradient, scaled by the learning rate.
> - Scale features; watch the loss to tune the learning rate.
