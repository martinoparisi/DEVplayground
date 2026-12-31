---
id: react-proj-expenses-3
title: "Gestore delle spese 3/3: filtri, riepilogo e salvataggio"
---
## Description
Completa il gestore:

- un `<select class="filter">` con `All` e le quattro categorie: la tabella e il totale mostrano solo la categoria scelta;
- una `<ul class="summary">` con un `<li>` per ogni categoria che ha spese, come `Food: €61.25`, ordinata dalla spesa più alta — copre sempre **tutte** le spese, non solo quelle filtrate;
- salvataggio: salva le spese come JSON in `localStorage` con la chiave `expenses` ogni volta che cambiano, e parti dalla lista salvata quando c'è (altrimenti da `EXPENSES`).

## Objective
Ricavare viste dallo stato e sincronizzare lo stato con il mondo esterno in un effetto.

## Explanation
Il filtro è l'unico nuovo pezzo di stato: le righe visibili, il totale e il riepilogo vengono tutti calcolati da `expenses` e `filter` a ogni render. Il salvataggio è un effetto collaterale, quindi sta in `useEffect` con `[expenses]` come dipendenza; l'inizializzatore pigro `useState(loadExpenses)` legge lo storage una volta sola.

## Hints
1. `const [filter, setFilter] = useState("All")`, poi `const visible = filter === "All" ? expenses : expenses.filter(…)`.
2. Riepilogo: accumula i totali per categoria in un oggetto, poi `Object.entries(totals).sort((a, b) => b[1] - a[1])`.
3. `useEffect(() => localStorage.setItem("expenses", JSON.stringify(expenses)), [expenses])`; stato iniziale `useState(() => JSON.parse(localStorage.getItem("expenses")) ?? EXPENSES)`.

## Test names
- Riepilogo ordinato per spesa
- Filtro per categoria
- Le spese vengono salvate
