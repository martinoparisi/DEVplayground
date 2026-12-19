## Meaning as geometry

Inside a model, every token (and every intermediate representation) is a **vector** of numbers — an **embedding**. Training arranges these vectors so that related meanings end up close together. Embedding APIs expose this for whole sentences: similar texts get similar vectors, which powers semantic search, clustering and recommendation.

## Cosine similarity

The usual measure of closeness is the **cosine** of the angle between two vectors: 1 for the same direction, 0 for unrelated, −1 for opposite.

```python
import math

def cosine(a, b):
    dot = sum(x * y for x, y in zip(a, b))
    return dot / (math.sqrt(sum(x * x for x in a)) * math.sqrt(sum(y * y for y in b)))

# Hand-made 3-d "embeddings": [animal, royalty, technology]
vectors = {
    "cat": [0.9, 0.0, 0.1], "dog": [0.95, 0.05, 0.0], "queen": [0.1, 0.95, 0.0],
    "king": [0.15, 0.9, 0.05], "laptop": [0.0, 0.05, 0.98],
}
for a, b in [("cat", "dog"), ("king", "queen"), ("cat", "laptop")]:
    print(f"{a:>6} ~ {b:<6} {cosine(vectors[a], vectors[b]):.3f}")
```

Real embeddings have hundreds or thousands of dimensions learned from data, but the arithmetic is identical.

## A tiny semantic search

Without a trained model, we can still build useful vectors: count words (a **bag of words**) and weight rare words higher (**TF-IDF**). It's the classic baseline behind search engines — and the retrieval step of RAG (lesson 4) works the same way with learned embeddings.

```python
import math
import re
from collections import Counter

documents = {
    "returns": "You can return any product within 30 days for a full refund.",
    "shipping": "Orders ship within 2 business days. Express shipping is available.",
    "warranty": "All electronics include a two year warranty against defects.",
    "payment": "We accept cards, bank transfers and PayPal. Payment is due at checkout.",
}
tokenize = lambda text: re.findall(r"[a-z]+", text.lower())
doc_tokens = {k: Counter(tokenize(v)) for k, v in documents.items()}
idf = {w: math.log(len(documents) / sum(w in c for c in doc_tokens.values())) + 1 for c in doc_tokens.values() for w in c}

def vector(counts):
    return {w: n * idf.get(w, 1.0) for w, n in counts.items()}

def similarity(a, b):
    dot = sum(a[w] * b.get(w, 0) for w in a)
    norm = math.sqrt(sum(v * v for v in a.values())) * math.sqrt(sum(v * v for v in b.values()))
    return dot / norm if norm else 0.0

query = vector(Counter(tokenize("how many days do I have to return a product?")))
ranking = sorted(documents, key=lambda k: similarity(query, vector(doc_tokens[k])), reverse=True)
print(ranking)
```

Word counting misses synonyms ("refund" vs "money back"); learned embeddings capture them — that's their advantage.

```quiz id=llm-emb-q1 type=single skill=llm-embeddings
? Two embeddings have cosine similarity 0.98. What does that suggest?
+ The texts are very similar in meaning
- The texts are unrelated
- The texts are exact opposites
- One text is 98% longer
> Cosine near 1 means the vectors point in almost the same direction.
```

```quiz id=llm-emb-q2 type=single skill=llm-embeddings
? Why does TF-IDF weight rare words higher?
+ Rare words say more about what a document is specifically about
- Rare words are shorter
- Common words are misspelled more often
- It reduces the vocabulary size
> Words like "the" appear everywhere and carry little information.
```

```exercise
llm-ex-search
```

> [!SUMMARY]
> - Embeddings map text to vectors; nearby vectors mean related content.
> - Cosine similarity compares directions of vectors.
> - TF-IDF bag-of-words is a solid baseline; learned embeddings add synonyms and context.
