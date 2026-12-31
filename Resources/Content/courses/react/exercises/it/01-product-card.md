---
id: react-ex-product-card
title: Scheda prodotto
---
## Description
In `App.jsx`, scrivi un componente `ProductCard` che riceve `name`, `price` (un numero) e un array facoltativo `tags`, e mostra:

```html
<article class="product">
  <h2>Mug</h2>
  <p class="price">€8.50</p>
  <ul><li>kitchen</li><li>gift</li></ul>
</article>
```

Mostra il prezzo con due decimali. Quando non ci sono tag, non mostrare affatto l'`<ul>`. L'app mostra già due schede.

## Objective
Scrivere un componente con props, un valore predefinito e un render condizionale.

## Explanation
Destrutturare le props con `tags = []` dà un valore predefinito, così `tags.length` è sempre sicuro. `cond && <ul>…</ul>` mostra la lista solo quando ci sono tag, e `toFixed(2)` formatta il prezzo.

## Hints
1. Destruttura: `function ProductCard({ name, price, tags = [] })`.
2. Usa `className="product"` e `className="price"`.
3. `{tags.length > 0 && <ul>…</ul>}` e `price.toFixed(2)`.

## Test names
- Due schede con i nomi
- I prezzi hanno due decimali
- Tag solo quando presenti
