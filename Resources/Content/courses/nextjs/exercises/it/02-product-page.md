---
id: next-ex-product-page
title: Dati dal server, isola sul client
---
## Description
`page.jsx` simula una pagina Next.js: `ProductPage` riceve `product` come prop (dati che avrebbe caricato un Server Component). Completala:

- `ProductPage` (in stile server, **niente hook**) mostra un `<h1>` con il nome, un `<p class="price">` con `€` e due decimali, e `<QuantityPicker max={product.stock} />`;
- `QuantityPicker` (l'isola client) mostra un `<button class="minus">`, uno `<span class="qty">` e un `<button class="plus">`; la quantità parte da 1 e resta tra 1 e `max`.

## Objective
Tenere il render dei dati libero dallo stato e isolare l'interattività in un piccolo componente.

## Explanation
Solo `QuantityPicker` ha uno stato, quindi in un'app reale solo lui invierebbe JavaScript al browser. La pagina gli passa dati serializzabili (`stock`).

## Hints
1. `ProductPage` si limita a mostrare il prodotto e `<QuantityPicker max={product.stock} />`.
2. In `QuantityPicker`, `const [qty, setQty] = useState(1)`.
3. Limita con `Math.max(1, q - 1)` e `Math.min(max, q + 1)`.

## Test names
- Dati mostrati dal server
- La quantità resta tra 1 e la giacenza
