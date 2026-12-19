---
id: pg-ex-schema
title: Una tabella ben tipizzata
---
## Description
Crea una tabella `products` con:

| Colonna | Tipo e regole |
|--------|----------------|
| `id` | chiave primaria `bigint` identity |
| `name` | `text`, obbligatoria, unica |
| `price` | `numeric(8,2)`, obbligatoria, deve essere ≥ 0 |
| `in_stock` | `boolean`, obbligatoria, predefinita `true` |
| `added_at` | `timestamptz`, obbligatoria, predefinita `now()` |

Inserisci `Keyboard` a 89.90 e `Cable` a 4.50 (il secondo non disponibile), poi seleziona `name, price, in_stock` ordinati per `price`.

## Objective
Scegliere tipi e vincoli di PostgreSQL.

## Explanation
Identity genera gli id; `numeric(8,2)` memorizza prezzi esatti; i default riempiono `in_stock` e `added_at`; i vincoli CHECK e UNIQUE rendono impossibili i dati non validi.

## Hints
1. `id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY` — non inserire tu gli id.
2. `price numeric(8,2) NOT NULL CHECK (price >= 0)`.
3. Usa `DEFAULT true` e `DEFAULT now()`.

## Test names
- Query finale
- Tipi delle colonne
- Vincoli
