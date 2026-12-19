---
id: rest-ex-pagination
title: Scaricare ogni pagina
---
## Description
Scrivi `async function fetchAll(path, pageSize)` che scarichi **tutti** gli elementi di una collezione paginata richiedendo `?_limit=pageSize&_page=1`, `2`, … (aggiungi con `&` se il percorso ha già una query string). Usa l'header di risposta `X-Total-Count` per sapere quando fermarti. Restituisci gli elementi in ordine e stampa il numero di richieste fatte come `requests N`.

## Objective
Usare correttamente un'API paginata.

## Explanation
Il totale preso dall'header decide quante pagine esistono, quindi il ciclo si ferma esattamente dopo l'ultima; una pagina vuota è una rete di sicurezza contro un totale incoerente.

## Hints
1. Tieni `page`, `items` e `total` (da `response.headers.get("x-total-count")`).
2. Cicla finché `items.length < total`.
3. Usa `&` invece di `?` quando il percorso contiene già una query.

## Test names
- Tutti i todo in pagine da 4
- Collezione filtrata
