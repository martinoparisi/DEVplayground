## Il significato come geometria

Dentro un modello, ogni token (e ogni rappresentazione intermedia) è un **vettore** di numeri — un **embedding**. L'addestramento dispone questi vettori in modo che i significati collegati finiscano vicini. Le API di embedding lo espongono per frasi intere: testi simili ricevono vettori simili, il che rende possibili la ricerca semantica, il clustering e le raccomandazioni.

## Similarità del coseno

La misura abituale di vicinanza è il **coseno** dell'angolo tra due vettori: 1 per la stessa direzione, 0 per vettori non collegati, −1 per direzioni opposte.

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

Gli embedding reali hanno centinaia o migliaia di dimensioni apprese dai dati, ma l'aritmetica è identica.

## Una piccola ricerca semantica

Anche senza un modello addestrato possiamo costruire vettori utili: contare le parole (un **bag of words**) e dare più peso alle parole rare (**TF-IDF**). È la baseline classica dietro i motori di ricerca — e il passo di recupero della RAG (lezione 4) funziona allo stesso modo con embedding appresi.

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

Contare le parole non coglie i sinonimi («refund» contro «money back»); gli embedding appresi sì — è questo il loro vantaggio.

```quiz id=llm-emb-q1 type=single skill=llm-embeddings
? Due embedding hanno similarità del coseno 0.98. Che cosa suggerisce?
+ I testi hanno un significato molto simile
- I testi non sono collegati
- I testi sono esattamente opposti
- Un testo è più lungo del 98%
> Un coseno vicino a 1 significa che i vettori puntano quasi nella stessa direzione.
```

```quiz id=llm-emb-q2 type=single skill=llm-embeddings
? Perché TF-IDF dà più peso alle parole rare?
+ Le parole rare dicono di più su ciò di cui tratta specificamente un documento
- Le parole rare sono più corte
- Le parole comuni vengono scritte male più spesso
- Riduce la dimensione del vocabolario
> Parole come «the» compaiono ovunque e portano poca informazione.
```

```exercise
llm-ex-search
```

> [!SUMMARY]
> - Gli embedding trasformano il testo in vettori; vettori vicini indicano contenuti collegati.
> - La similarità del coseno confronta le direzioni dei vettori.
> - Il bag of words TF-IDF è una baseline solida; gli embedding appresi aggiungono sinonimi e contesto.
