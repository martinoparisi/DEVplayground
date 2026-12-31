## Prevedere il token successivo

Un grande modello linguistico (LLM) fa una cosa sola: data una sequenza di **token**, restituisce una probabilità per ogni possibile token successivo. Generare testo significa scegliere un token, aggiungerlo e ripetere. Tutto il resto — rispondere alle domande, scrivere codice, tradurre — emerge dal farlo estremamente bene, dopo un addestramento su enormi quantità di testo a prevedere il token successivo.

## I token sono pezzi di parole

I modelli non vedono caratteri né parole intere: vedono **token** presi da un vocabolario fisso (spesso da 50.000 a 200.000 voci). Le parole comuni sono un solo token, quelle rare vengono divise in pezzi. Il **byte-pair encoding** (BPE) costruisce un vocabolario così unendo ripetutamente la coppia di simboli adiacenti più frequente:

```python
from collections import Counter

corpus = ["low", "lower", "lowest", "newer", "wider", "new"]
words = [list(w) + ["</w>"] for w in corpus]          # start from characters

def most_frequent_pair(words):
    pairs = Counter()
    for symbols in words:
        pairs.update(zip(symbols, symbols[1:]))
    return pairs.most_common(1)[0][0]

def merge(words, pair):
    merged = []
    for symbols in words:
        out, i = [], 0
        while i < len(symbols):
            if i + 1 < len(symbols) and (symbols[i], symbols[i + 1]) == pair:
                out.append(symbols[i] + symbols[i + 1]); i += 2
            else:
                out.append(symbols[i]); i += 1
        merged.append(out)
    return merged

for step in range(5):
    pair = most_frequent_pair(words)
    words = merge(words, pair)
    print(f"merge {step + 1}: {pair[0]} + {pair[1]}")
print(words[1], words[2])
```

Dopo qualche unione, frammenti frequenti come `low` ed `er` diventano token singoli. I tokenizer reali lavorano sui byte, quindi qualsiasi testo (emoji, codice, qualsiasi lingua) si può codificare.

## Perché i token ti riguardano

- **Finestra di contesto**: i modelli leggono un numero limitato di token alla volta (prompt + risposta).
- **Costo e velocità**: le API fanno pagare per token, e il tempo di generazione cresce con i token in uscita.
- **Stranezze**: contare le lettere o invertire le parole è difficile per i modelli perché vedono token, non caratteri. Una regola approssimativa per l'inglese: 1 token ≈ ¾ di parola.

```quiz id=llm-tok-q1 type=single skill=llm-tokens
? Che cosa restituisce un modello linguistico a ogni passo di generazione?
+ Una distribuzione di probabilità sul token successivo
- Una frase completa
- Il significato del prompt come query di database
- Un'unica risposta fissa
> Il testo viene prodotto un token alla volta campionando da quella distribuzione.
```

```quiz id=llm-tok-q2 type=truefalse skill=llm-tokens
? Una parola rara di solito viene divisa in più token.
= true
> I vocabolari BPE tengono intere le parole frequenti e costruiscono quelle rare a pezzi.
```

```exercise
llm-ex-bpe
```

> [!SUMMARY]
> - Gli LLM prevedono il token successivo; la generazione ripete quella previsione.
> - BPE costruisce un vocabolario unendo le coppie di simboli frequenti; le parole rare diventano più token.
> - I token determinano i limiti del contesto, il costo e alcuni modi di sbagliare sorprendenti.
