## Fitting the training set is the easy part

A network with enough parameters can memorise any training set — including pure noise. What matters is **generalisation**: performance on new data. Watch two curves during training: training loss and **validation** loss. When validation loss stops falling and starts rising while training loss keeps dropping, the model is overfitting.

```python runtime=python-torch
import torch
from torch import nn

torch.manual_seed(0)
x = torch.linspace(-1, 1, 30).unsqueeze(1)
y = x ** 3 + 0.1 * torch.randn_like(x)                     # a simple curve plus noise
x_val = torch.linspace(-0.97, 0.97, 30).unsqueeze(1)
y_val = x_val ** 3

def run(weight_decay, dropout):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(1, 128), nn.ReLU(), nn.Dropout(dropout), nn.Linear(128, 128), nn.ReLU(), nn.Linear(128, 1))
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01, weight_decay=weight_decay)
    for _ in range(1500):
        model.train()
        loss = nn.functional.mse_loss(model(x), y)
        optimizer.zero_grad(); loss.backward(); optimizer.step()
    model.eval()
    with torch.no_grad():
        return loss.item(), nn.functional.mse_loss(model(x_val), y_val).item()

plain = run(0.0, 0.0)
regularised = run(1e-3, 0.2)
print(f"no regularisation: train {plain[0]:.4f}  validation {plain[1]:.4f}")
print(f"dropout + decay:   train {regularised[0]:.4f}  validation {regularised[1]:.4f}")
print("regularised model fits the training noise less:", regularised[0] > plain[0])
```

## The regularisation toolbox

- **More data** (or **data augmentation**: flipped/cropped images, noise) — the most effective fix.
- **Weight decay** (L2 regularisation): penalises large weights, preferring smoother functions.
- **Dropout**: randomly zeroes activations during training, so the network can't depend on any single unit. It's disabled in `model.eval()`.
- **Early stopping**: keep the weights from the epoch with the best validation loss.
- **Smaller models**: fewer parameters, less capacity to memorise.

## Normalisation and initialisation

Training is easier when every layer receives inputs with a stable scale. **Batch normalisation** and **layer normalisation** re-centre and re-scale activations inside the network; good **initialisation** (Kaiming/He for ReLU) starts weights at the right scale. Both reduce vanishing/exploding gradients and allow higher learning rates.

```quiz id=dl-gen-q1 type=single skill=dl-generalisation
? Training loss keeps decreasing; validation loss reached its minimum at epoch 12 and has risen since. What do you do?
+ Use the weights from epoch 12 (early stopping) and/or add regularisation
- Train for many more epochs
- Increase the learning rate
- Remove the validation set
> Rising validation loss with falling training loss is overfitting.
```

```quiz id=dl-gen-q2 type=truefalse skill=dl-generalisation
? Dropout is active during inference in `model.eval()` mode.
= false
> eval() disables dropout so predictions are deterministic and use the full network.
```

```exercise
dl-ex-softmax
```

> [!SUMMARY]
> - Monitor validation loss: a widening gap from training loss means overfitting.
> - Regularise with more/augmented data, weight decay, dropout, early stopping, smaller models.
> - Normalisation layers and proper initialisation keep training stable.
