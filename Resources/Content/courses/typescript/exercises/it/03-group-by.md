---
id: ts-ex-group-by
title: Un groupBy generico
---
## Description
Scrivi una funzione generica

```typescript norun
function groupBy<T, K extends string>(items: T[], keyOf: (item: T) => K): Record<K, T[]>
```

che raggruppi gli elementi in array secondo la chiave restituita da `keyOf`, mantenendo l'ordine originale dentro ogni gruppo.

## Objective
Scrivere una funzione generica il cui tipo di output dipende dagli input.

## Explanation
`T` lega il tipo degli elementi dell'array in ingresso a quello degli elementi dei gruppi; `K` cattura le chiavi possibili, quindi il tipo del risultato è `Record<K, T[]>`. `??=` crea l'array la prima volta che compare una chiave.

## Hints
1. Dichiara i parametri di tipo `<T, K extends string>` e usali nei parametri e nel tipo di ritorno.
2. Parti da un oggetto vuoto con tipo `Record<K, T[]>`.
3. Per ogni elemento, calcola la chiave e aggiungi l'elemento a `groups[key]`, creando l'array se serve (`??= []`).

## Test names
- Raggruppa le parole per classe di lunghezza
- Risultato tipizzato
