---
id: astro-ex-static-paths
title: getStaticPaths con paginazione
---
## Description
Implementa `paginate(items, { pageSize, base })` come l'helper di Astro. Restituisce una voce per pagina:

```js
{ params: { page: "2" }, props: { page: { data, currentPage: 2, lastPage: 3, total: 7, url: { prev: "/blog/1", next: "/blog/3" } } } }
```

- le pagine sono numerate da 1; `params.page` è una stringa;
- `url.prev` è `null` nella prima pagina e `url.next` è `null` nell'ultima;
- un elenco vuoto produce comunque una pagina (vuota).

Poi scrivi `getStaticPaths(posts)` che tenga solo i post non in bozza, li ordini per `date` (dal più recente) e li pagini con `pageSize: 2` e `base: "/blog"`.

## Objective
Generare l'elenco delle pagine che una build statica deve produrre.

## Explanation
`Math.ceil(length / pageSize)` dà il numero di pagine (almeno 1). Ogni pagina prende la sua porzione di elementi e calcola gli URL vicini, che i template usano per i link «precedente/successivo».

## Hints
1. `lastPage = Math.max(1, Math.ceil(items.length / pageSize))`.
2. Usa `Array.from({ length: lastPage }, (_, i) => …)` e `slice`.
3. Filtra le bozze e ordina per stringa della data decrescente prima di paginare.

## Test names
- Pagine del blog
- Elenco vuoto
