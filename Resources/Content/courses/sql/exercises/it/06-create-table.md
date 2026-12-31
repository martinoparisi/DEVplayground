---
id: sql-ex-create-table
title: Progetta una tabella delle recensioni
---
## Description
Crea una tabella `reviews` con esattamente queste colonne, in quest'ordine:

| Colonna | Tipo | Regole |
|--------|------|-------|
| `id` | `INTEGER` | chiave primaria |
| `product_id` | `INTEGER` | obbligatoria, riferisce `products(id)` |
| `customer_id` | `INTEGER` | obbligatoria, riferisce `customers(id)` |
| `rating` | `INTEGER` | obbligatoria, tra 1 e 5 (CHECK) |
| `comment` | `TEXT` | facoltativa |

Poi inserisci una recensione: il cliente 1 dà 5 stelle al prodotto 5 con il commento `Classic`.

## Objective
Tradurre i requisiti in tipi e vincoli.

## Explanation
`NOT NULL` rende obbligatorie le colonne, `REFERENCES` crea le chiavi esterne e `CHECK` limita il voto. I test confrontano la definizione della tabella e i suoi vincoli con il progetto di riferimento, e verificano la riga inserita.

## Hints
1. Ogni colonna è `nome TIPO vincoli`, separate da virgole.
2. Obbligatoria → `NOT NULL`; chiave esterna → `REFERENCES products(id)`.
3. `rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5)`.

## Test names
- Colonne, tipi, obbligatorietà e chiave
- Chiavi esterne
- Il voto viene controllato
- La recensione è stata inserita
