---
id: py2-ex-json-report
title: Report di vendita in JSON
---
## Description
Lo standard input è un array JSON di ordini: ognuno ha `customer`, `status` (`"paid"` o `"cancelled"`) e `items` (ciascuno con `name`, `price` e `qty`). Considerando solo gli ordini **pagati**, costruisci un report con:

- `orders`: quanti ordini pagati;
- `revenue`: il totale di `price × qty`, arrotondato a 2 decimali;
- `top_customer`: il cliente che ha speso di più (o `null` quando non ce ne sono);
- `best_seller`: il nome dell'articolo con la quantità totale più alta (o `null`).

Scrivilo in `report.json` con `indent=2` e chiavi ordinate usando `pathlib`, poi stampa il contenuto del file.

## Objective
Analizzare JSON, aggregare dati e scrivere un file JSON.

## Explanation
`json.load` trasforma l'input in liste e dizionari. Due `Counter` accumulano in una sola passata la spesa per cliente e la quantità per articolo; `most_common(1)` dà i primi. `None` diventa `null` nell'output JSON, e `sort_keys=True` rende il file stabile e facile da confrontare.

## Hints
1. Prima filtra: `paid = [o for o in orders if o["status"] == "paid"]`.
2. Usa oggetti `Counter()` e aggiungi `price * qty` per cliente e `qty` per nome di articolo.
3. `Path("report.json").write_text(json.dumps(report, indent=2, sort_keys=True), encoding="utf-8")`.

## Test names
- Report
- Niente di pagato
