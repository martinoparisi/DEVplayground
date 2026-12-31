## Convolutional networks (vision)

Images have structure: nearby pixels are related, and a cat is a cat wherever it appears. A **convolution** slides a small filter (e.g. 3×3) across the image, computing a weighted sum at each position — detecting the same pattern (an edge, a texture) everywhere with very few weights. Stacking convolutions and **pooling** builds features from edges to shapes to objects.

The output size of a convolution along one dimension is `floor((input + 2·padding − kernel) / stride) + 1`:

```python runtime=python-torch
import torch
from torch import nn

image_batch = torch.zeros(8, 3, 32, 32)                 # 8 RGB images of 32×32
conv = nn.Conv2d(in_channels=3, out_channels=16, kernel_size=3, padding=1)
pool = nn.MaxPool2d(2)
features = pool(torch.relu(conv(image_batch)))
print(features.shape)                                    # padding=1 keeps 32×32, pooling halves it
print(sum(p.numel() for p in conv.parameters()), "weights in the conv layer")
print(nn.Conv2d(3, 8, kernel_size=5, stride=2)(image_batch).shape)
```

## Recurrent networks (sequences)

Text, audio and time series are sequences. A **recurrent** network reads one element at a time and carries a hidden **state** forward, so each output can depend on everything seen so far. LSTMs and GRUs add gates to remember information over longer spans. Their weakness: processing is sequential (slow) and very long-range dependencies are still hard.

## Attention and Transformers (language and beyond)

**Attention** lets every element of a sequence look directly at every other element and decide how much to use each one. Each token produces a **query**, a **key** and a **value**; the weights are `softmax(Q·Kᵀ / √d)` and the output is the weighted sum of values. **Transformers** stack attention layers (with feed-forward layers and residual connections) and power today's large language models, image models and more.

```python runtime=python-torch
import torch

torch.manual_seed(0)
tokens, d = 4, 8
x = torch.randn(tokens, d)                       # 4 token embeddings
Wq, Wk, Wv = (torch.randn(d, d) * 0.3 for _ in range(3))
Q, K, V = x @ Wq, x @ Wk, x @ Wv
weights = torch.softmax(Q @ K.T / d ** 0.5, dim=-1)
output = weights @ V
print(weights.shape, output.shape)
print("each row of weights sums to 1:", torch.allclose(weights.sum(dim=-1), torch.ones(tokens)))
```

Because all tokens are processed in parallel, Transformers train efficiently on GPUs — at the cost of attention being quadratic in sequence length.

```quiz id=dl-arch-q1 type=single skill=dl-architectures
? A 28×28 image goes through a convolution with kernel 5, stride 1, no padding. What is the output width?
+ 24
- 28
- 23
- 14
> (28 + 0 − 5) / 1 + 1 = 24.
```

```quiz id=dl-arch-q2 type=multiple skill=dl-architectures
? Which statements about attention are true?
+ Each output is a weighted average of value vectors
+ The weights come from comparing queries with keys
+ All positions can be computed in parallel
- It requires processing tokens one after another like an RNN
> Parallelism over positions is a key advantage over RNNs.
```

```exercise
dl-ex-attention
```

> [!SUMMARY]
> - CNNs share small filters across images; output size = ⌊(n + 2p − k)/s⌋ + 1.
> - RNNs carry a hidden state through sequences; LSTMs/GRUs gate memory.
> - Attention = softmax(QKᵀ/√d)·V; Transformers stack it and dominate modern AI.
