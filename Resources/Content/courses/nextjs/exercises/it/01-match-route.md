---
id: next-ex-match-route
title: Associare un URL a una route
---
## Description
Implementa le regole di corrispondenza dell'App Router. `matchRoute(routes, pathname)` riceve degli schemi di route scritti come percorsi di cartelle (`"/"`, `"/about"`, `"/blog/[slug]"`, `"/shop/[...path]"`) e il percorso di un URL. Restituisci `{ route, params }` per la corrispondenza migliore, oppure `null`:

- i segmenti statici devono corrispondere esattamente; `[nome]` corrisponde a un segmento; `[...nome]` corrisponde a uno o più segmenti rimanenti (come array);
- quando corrispondono più route, preferisci quella con più segmenti **statici**, poi quella senza catch-all;
- le barre finali vengono ignorate.

## Objective
Tradurre in codice le convenzioni del routing basato sul file system.

## Explanation
Ogni schema viene confrontato segmento per segmento. Un catch-all deve essere l'ultimo segmento e assorbe tutto ciò che resta; altrimenti il numero di segmenti deve essere uguale. Un punteggio che conta prima i segmenti statici e poi penalizza i catch-all riproduce la regola di Next.js «vince la route più specifica».

## Hints
1. Dividi entrambe le stringhe su `/` e scarta le parti vuote (così vengono ignorate anche le barre finali).
2. Riconosci `[x]` e `[...x]` con le espressioni regolari; raccogli i parametri strada facendo.
3. Tieni il candidato con il punteggio migliore: segmenti statici × 2, +1 se non è un catch-all.

## Test names
- Route statiche e dinamiche
- Specificità
