---
id: js2-ex-paginate
title: Paginazione pigra
---
## Description
Un'API restituisce pagine come `{ items: [...], next: 2 }` da `fetchPage(cursor)`; il primo cursore è `0` e `next` è `null` nell'ultima pagina. Scrivi:

- `async function* paginate(fetchPage)` che produca ogni elemento di ogni pagina, in ordine;
- `async function firstMatching(source, predicate, limit)` che raccolga fino a `limit` elementi di un iterabile asincrono per cui `predicate` è vero e **si fermi appena ne ha abbastanza** — così non vengono scaricate pagine inutili.

## Objective
Scrivere un generatore asincrono e consumarlo in modo pigro.

## Explanation
Il generatore chiede una pagina solo quando chi lo consuma chiede più elementi di quelli prodotti finora. Il `break` nel ciclo `for await` chiude il generatore, quindi il ciclo che segue `next` non viene più eseguito e le pagine successive non vengono mai scaricate.

## Hints
1. Cicla `while (cursor !== null)`: `await fetchPage(cursor)`, `yield* items`, `cursor = next`.
2. `for await (const item of source)` in `firstMatching`; aggiungi gli elementi che corrispondono.
3. `break` appena hai `limit` elementi — è questo che ferma gli scaricamenti.

## Test names
- Tutti gli elementi, in ordine
- Si ferma presto
