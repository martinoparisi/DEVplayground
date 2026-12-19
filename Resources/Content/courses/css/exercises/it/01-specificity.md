---
id: css-ex-specificity
title: Perché non è rosso?
---
## Description
Il paragrafo con classe `highlight` dovrebbe essere **crimson**, ma resta grigio. Gli altri paragrafi devono restare grigi.

Correggi `style.css` **senza** usare `!important` e senza modificare l'HTML. Capisci quale regola vince e perché.

## Objective
Ragionare sulla specificità invece di forzare gli stili.

## Explanation
`#content p` ha specificità (1,0,1); `.highlight` solo (0,1,0), quindi vince il grigio anche se `.highlight` viene dopo. `#content .highlight` è (1,1,0), che batte (1,0,1). Una soluzione ancora migliore nel lungo periodo è evitare l'id nella prima regola (per esempio `.content p`), tenendo bassa la specificità.

## Hints
1. Calcola la specificità di entrambi i selettori come (id, classi, tipi).
2. L'ordine nel sorgente conta solo a parità di specificità.
3. Dai più specificità alla regola dell'evidenziazione, per esempio `#content .highlight`.

## Test names
- L'evidenziazione è crimson
- Gli altri paragrafi restano grigi
