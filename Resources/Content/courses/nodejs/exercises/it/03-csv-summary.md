---
id: node-ex-csv-summary
title: Leggere un CSV in streaming
---
## Description
Scrivi `async function summarize(filePath)` che legga un file CSV **riga per riga** (con `readline` su uno stream di lettura). La prima riga è un'intestazione `product,quantity,price`. Restituisci un oggetto:

```js
{ rows: 3, revenue: 41.5, best: "mug" }
```

- `revenue` è la somma di `quantity * price`, arrotondata a 2 decimali;
- `best` è il prodotto con l'incasso più alto;
- salta le righe vuote.

I test scrivono un file e chiamano la tua funzione.

## Objective
Usare `fs.createReadStream`, `readline` e `for await`.

## Explanation
`readline` produce le righe man mano che il file scorre, quindi la memoria resta costante. Una `Map` accumula l'incasso per prodotto, e il migliore viene trovato in una passata finale.

## Hints
1. `readline.createInterface({ input: createReadStream(filePath), crlfDelay: Infinity })`.
2. `for await (const line of reader)` — salta l'intestazione e le righe vuote.
3. Tieni una `Map` prodotto → incasso; arrotonda con `Math.round(x * 100) / 100`.

## Test names
- File piccolo
- File grande
