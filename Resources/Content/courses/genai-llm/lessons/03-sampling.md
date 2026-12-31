## From probabilities to text

The model gives a probability for each possible next token. How we **choose** one changes the output dramatically:

- **Greedy**: always take the most likely token — deterministic, often repetitive.
- **Sampling**: draw a token at random according to the probabilities — varied, sometimes surprising.
- **Temperature** `T` rescales the logits before softmax: `T < 1` sharpens the distribution (safer, more predictable), `T > 1` flattens it (more creative, more errors).
- **Top-k** / **top-p** keep only the k most likely tokens (or the smallest set reaching probability p) before sampling, cutting off nonsense tails.

## A miniature language model

A **bigram** model predicts the next word from the current word alone, using counts from a corpus. It's absurdly small compared with an LLM, but generation works exactly the same way:

```python
import math
import random
from collections import Counter, defaultdict

corpus = ("the cat sat on the mat . the dog sat on the rug . the cat saw the dog . "
          "the dog saw the cat on the mat .").split()
following = defaultdict(Counter)
for current, nxt in zip(corpus, corpus[1:]):
    following[current][nxt] += 1

def distribution(word, temperature=1.0):
    counts = following[word]
    logits = {w: math.log(c) / temperature for w, c in counts.items()}
    biggest = max(logits.values())
    exps = {w: math.exp(l - biggest) for w, l in logits.items()}
    total = sum(exps.values())
    return {w: e / total for w, e in exps.items()}

def generate(start, length, temperature, seed):
    rng = random.Random(seed)
    words = [start]
    for _ in range(length):
        probs = distribution(words[-1], temperature)
        words.append(rng.choices(list(probs), weights=list(probs.values()))[0])
    return " ".join(words)

print({w: round(p, 2) for w, p in distribution("the").items()})
print({w: round(p, 2) for w, p in distribution("the", temperature=0.3).items()})
print(generate("the", 8, temperature=1.0, seed=3))
print(generate("the", 8, temperature=0.2, seed=3))
```

With a low temperature the model almost always picks "cat" or "dog" after "the"; with temperature 1 it follows the corpus frequencies. Fixing the random **seed** makes a sampled output reproducible — useful for testing.

## What scale adds

An LLM replaces the bigram table with a Transformer that conditions on thousands of previous tokens, and replaces counts with billions of learned parameters. Training on vast text (pre-training), then on curated instructions and human feedback (fine-tuning), turns next-token prediction into a helpful assistant — but the generation loop is the one above.

```quiz id=llm-samp-q1 type=single skill=llm-sampling
? You want an LLM to extract invoice fields consistently. Which setting fits?
+ Low temperature (e.g. 0–0.2)
- High temperature (e.g. 1.5)
- Top-k with k = vocabulary size and temperature 2
- Random seed changes on every call
> Extraction needs predictable, high-probability outputs.
```

```quiz id=llm-samp-q2 type=truefalse skill=llm-sampling
? Greedy decoding always produces the same output for the same prompt and model.
= true
> It's deterministic: always the most likely token.
```

```exercise
llm-ex-sampling
```

> [!SUMMARY]
> - Generation = repeatedly choosing a next token from the model's distribution.
> - Temperature reshapes the distribution; top-k/top-p trim unlikely tokens; seeds make sampling reproducible.
> - LLMs scale the same loop up with Transformers and massive training.
