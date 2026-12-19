---
id: next-ex-product-page
title: Server data, client island
kind: write
difficulty: intermediate
runtime: web
lesson: next-components
skills: next-components
---
## Description
`page.jsx` simulates a Next.js page: `ProductPage` receives `product` as a prop (data a Server Component would have loaded). Complete it:

- `ProductPage` (server-style, **no hooks**) renders an `<h1>` with the name, a `<p class="price">` with `€` and two decimals, and `<QuantityPicker max={product.stock} />`;
- `QuantityPicker` (the client island) renders a `<button class="minus">`, a `<span class="qty">` and a `<button class="plus">`; the quantity starts at 1 and stays between 1 and `max`.

## Objective
Keep data rendering free of state and isolate interactivity in a small component.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://react.js"></script>
  <script src="dplib://jsx.js"></script>
</head>
<body>
  <div id="root"></div>
  <script type="text/jsx" src="page.jsx"></script>
</body>
</html>
```
```jsx file=page.jsx
import { createRoot } from "react-dom/client";

function QuantityPicker({ max }) {
  return <span className="qty">1</span>;
}

function ProductPage({ product }) {
  return <h1>{product.name}</h1>;
}

const product = { id: 7, name: "Mechanical keyboard", price: 89, stock: 3 };
createRoot(document.getElementById("root")).render(<ProductPage product={product} />);
```

## Solution
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://react.js"></script>
  <script src="dplib://jsx.js"></script>
</head>
<body>
  <div id="root"></div>
  <script type="text/jsx" src="page.jsx"></script>
</body>
</html>
```
```jsx file=page.jsx
import { useState } from "react";
import { createRoot } from "react-dom/client";

// "use client" — the only interactive part
function QuantityPicker({ max }) {
  const [qty, setQty] = useState(1);
  return (
    <div>
      <button className="minus" onClick={() => setQty(q => Math.max(1, q - 1))}>−</button>
      <span className="qty">{qty}</span>
      <button className="plus" onClick={() => setQty(q => Math.min(max, q + 1))}>+</button>
    </div>
  );
}

// Server Component: renders data, no hooks
function ProductPage({ product }) {
  return (
    <article>
      <h1>{product.name}</h1>
      <p className="price">€{product.price.toFixed(2)}</p>
      <QuantityPicker max={product.stock} />
    </article>
  );
}

const product = { id: 7, name: "Mechanical keyboard", price: 89, stock: 3 };
createRoot(document.getElementById("root")).render(<ProductPage product={product} />);
```

## Explanation
Only `QuantityPicker` holds state, so in a real app only it would ship JavaScript to the browser. The page passes serializable data (`stock`) down to it.

## Hints
1. `ProductPage` just renders the product and `<QuantityPicker max={product.stock} />`.
2. In `QuantityPicker`, `const [qty, setQty] = useState(1)`.
3. Clamp with `Math.max(1, q - 1)` and `Math.min(max, q + 1)`.

## Tests
```test name="Server-rendered data"
document.querySelector("h1").textContent === "Mechanical keyboard" && document.querySelector(".price").textContent === "€89.00"
```
```test name="Quantity stays between 1 and stock"
(async () => {
  const tick = () => new Promise(r => setTimeout(r, 25));
  const qty = () => document.querySelector(".qty").textContent;
  document.querySelector(".minus").click(); await tick();
  const low = qty();
  for (let i = 0; i < 5; i++) { document.querySelector(".plus").click(); await tick(); }
  return low === "1" && qty() === "3";
})()
```
