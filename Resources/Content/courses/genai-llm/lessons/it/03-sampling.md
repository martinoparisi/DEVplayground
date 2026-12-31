## Dalle probabilità al testo

Il modello dà una probabilità per ogni possibile token successivo. Il modo in cui ne **scegliamo** uno cambia drasticamente l'output:

- **Greedy**: prendi sempre il token più probabile — deterministico, spesso ripetitivo.
- **Campionamento**: estrai un token a caso secondo le probabilità — vario, a volte sorprendente.
- La **temperatura** `T` riscala i logit prima della softmax: `T < 1` rende più appuntita la distribuzione (più sicura, più prevedibile), `T > 1` la appiattisce (più creativa, più errori).
- **Top-k** / **top-p** tengono solo i k token più probabili (o il più piccolo insieme che raggiunge la probabilità p) prima di campionare, tagliando le code senza senso.

## Un modello linguistico in miniatura

Un modello a **bigrammi** prevede la parola successiva solo dalla parola corrente, usando i conteggi di un corpus. È ridicolmente piccolo rispetto a un LLM, ma la generazione funziona esattamente allo stesso modo:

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

Con una temperatura bassa il modello sceglie quasi sempre «cat» o «dog» dopo «the»; con temperatura 1 segue le frequenze del corpus. Fissare il **seed** casuale rende riproducibile un output campionato — utile per i test.

## Che cosa aggiunge la scala

Un LLM sostituisce la tabella dei bigrammi con un Transformer che si basa su migliaia di token precedenti, e sostituisce i conteggi con miliardi di parametri appresi. L'addestramento su enormi quantità di testo (pre-training), poi su istruzioni curate e feedback umano (fine-tuning), trasforma la previsione del token successivo in un assistente utile — ma il ciclo di generazione è quello qui sopra.

```quiz id=llm-samp-q1 type=single skill=llm-sampling
? Vuoi che un LLM estragga i campi delle fatture in modo coerente. Quale impostazione è adatta?
+ Temperatura bassa (per esempio 0–0.2)
- Temperatura alta (per esempio 1.5)
- Top-k con k = dimensione del vocabolario e temperatura 2
- Un seed casuale che cambia a ogni chiamata
> L'estrazione ha bisogno di output prevedibili e ad alta probabilità.
```

```quiz id=llm-samp-q2 type=truefalse skill=llm-sampling
? La decodifica greedy produce sempre lo stesso output per lo stesso prompt e lo stesso modello.
= true
> È deterministica: sempre il token più probabile.
```

```exercise
llm-ex-sampling
```

> [!SUMMARY]
> - Generazione = scegliere ripetutamente un token successivo dalla distribuzione del modello.
> - La temperatura rimodella la distribuzione; top-k/top-p tagliano i token improbabili; i seed rendono riproducibile il campionamento.
> - Gli LLM portano lo stesso ciclo su larga scala con i Transformer e un addestramento enorme.
