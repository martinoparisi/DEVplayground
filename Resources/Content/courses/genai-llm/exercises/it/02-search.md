---
id: llm-ex-search
title: Ricerca per similarità del coseno
---
## Description
`embeddings` associa gli id dei documenti a dei vettori (liste di float). Scrivi:

- `cosine(a, b)` — la similarità del coseno (restituisci 0.0 se uno dei due vettori ha lunghezza zero);
- `search(query, embeddings, k)` — gli id dei `k` documenti più simili con i loro punteggi arrotondati a 3 decimali, come lista di `(id, score)`, dal migliore (parità per id).

## Objective
Implementare il nucleo di una ricerca vettoriale.

## Explanation
Normalizzare per le lunghezze dei vettori fa dipendere il punteggio solo dalla direzione, non dalla grandezza — così un documento lungo non viene favorito solo perché ha numeri più grandi.

## Hints
1. Dividi il prodotto scalare per il prodotto delle due norme.
2. Proteggiti dai vettori di lunghezza zero.
3. Ordina per `(-score, id)` e prendi i primi `k`.

## Test names
- Classifica
