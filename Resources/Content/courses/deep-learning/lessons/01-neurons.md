## A neuron is a tiny function

An artificial neuron takes inputs `x₁…xₙ`, multiplies each by a **weight**, adds a **bias**, and passes the sum through an **activation function**: `output = activation(w·x + b)`. A **layer** is many neurons reading the same inputs; a **network** stacks layers, each feeding the next.

```python
import math

def neuron(inputs, weights, bias, activation):
    z = sum(x * w for x, w in zip(inputs, weights)) + bias
    return activation(z)

relu = lambda z: max(0.0, z)
sigmoid = lambda z: 1 / (1 + math.exp(-z))

x = [0.5, -1.0, 2.0]
print(round(neuron(x, [0.4, 0.3, 0.2], 0.1, relu), 3))
print(round(neuron(x, [0.4, 0.3, 0.2], 0.1, sigmoid), 3))
print(round(neuron(x, [-1.0, 1.0, -1.0], 0.0, relu), 3))
```

## Why activations must be non-linear

Without a non-linear activation, stacking layers is pointless: a linear function of a linear function is still linear, so a 100-layer network would equal a single layer. Non-linearities let networks model curves, interactions and decision boundaries of any shape.

| Activation | Formula | Typical use |
|------------|---------|-------------|
| ReLU | max(0, z) | hidden layers (default) |
| sigmoid | 1 / (1 + e^−z) | probability of one class |
| tanh | (e^z − e^−z) / (e^z + e^−z) | hidden layers, centred at 0 |
| softmax | e^zᵢ / Σ e^zⱼ | probabilities over many classes |

## From scores to probabilities

A classifier's last layer outputs one **logit** (score) per class. **Softmax** turns them into probabilities that sum to 1, and **cross-entropy** measures how much probability went to the correct class:

```python
import math

def softmax(logits):
    biggest = max(logits)                       # subtract the max for numerical stability
    exps = [math.exp(z - biggest) for z in logits]
    total = sum(exps)
    return [e / total for e in exps]

def cross_entropy(logits, target):
    return -math.log(softmax(logits)[target])

logits = [2.0, 1.0, 0.1]                        # cat, dog, bird
probs = softmax(logits)
print([round(p, 3) for p in probs], round(sum(probs), 6))
print("loss if it's a cat:", round(cross_entropy(logits, 0), 3))
print("loss if it's a bird:", round(cross_entropy(logits, 2), 3))
```

Confident correct predictions give a small loss; confident wrong ones a large loss — exactly the signal training needs.

```quiz id=dl-neuron-q1 type=single skill=dl-neurons
? Why do networks need non-linear activation functions?
+ Without them, any stack of layers collapses into a single linear function
- They make training faster on GPUs
- They keep weights positive
- They normalise the inputs
> Composition of linear maps is linear; non-linearity gives depth its power.
```

```quiz id=dl-neuron-q2 type=predict skill=dl-neurons lang=python
? What does this print?
~~~
relu = lambda z: max(0, z)
weights, bias = [2, -1], -1
for x in ([1, 1], [2, 0], [0, 3]):
    print(relu(sum(a * b for a, b in zip(x, weights)) + bias), end=" ")
print()
~~~
= 0 3 0
> z values are 0, 3 and −4; ReLU clips the negative one to 0.
```

```exercise
dl-ex-perceptron
```

> [!SUMMARY]
> - Neuron = activation(weights · inputs + bias); layers stack neurons.
> - Non-linear activations (ReLU, tanh, sigmoid) make depth useful.
> - Softmax converts logits to probabilities; cross-entropy scores them against the true class.
