---
id: llm-ex-rag
title: Costruire un prompt RAG
---
## Description
Scrivi `build_prompt(question, passages, k=2)`:

1. dai un punteggio a ogni passaggio `(id, text)` in base al numero di parole minuscole **distinte** (solo lettere) che ha in comune con la domanda, ignorando le stop word `{"the", "a", "an", "is", "are", "do", "i", "how", "what", "to", "of", "for", "in", "my"}`;
2. tieni i `k` passaggi migliori con punteggio > 0 (parità: ordine originale);
3. restituisci il prompt:

```text
Answer using only the context and cite passage ids.
Context:
[faq-2] Returns are accepted within 30 days.
Question: How long do I have for returns?
```

Se nessun passaggio ha un punteggio sopra 0, la riga del contesto è `(no relevant passages)` e la riga dell'istruzione viene sostituita da `Say that you don't know.`

## Objective
Implementare i passi di recupero e di composizione del prompt della RAG.

## Explanation
L'intersezione di insiemi conta le parole significative in comune; le stop word vengono tolte così «how» o «the» non fanno sembrare pertinente ogni passaggio. Quando il recupero non trova nulla, il prompt dice esplicitamente al modello di non tirare a indovinare — una protezione semplice ma efficace contro le allucinazioni.

## Hints
1. Estrai le parole con `re.findall(r"[a-z]+", text.lower())` e togli le stop word.
2. Punteggio = dimensione dell'intersezione; tieni l'indice originale per le parità.
3. Componi le righe esattamente come mostrato.

## Test names
- Passaggi pertinenti
