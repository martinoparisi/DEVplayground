---
id: react-ex-product-card
title: Product card
kind: write
difficulty: beginner
runtime: web
lesson: react-components
skills: react-components
---
## Description
In `App.jsx`, write a `ProductCard` component that receives `name`, `price` (a number) and an optional `tags` array, and renders:

```html
<article class="product">
  <h2>Mug</h2>
  <p class="price">€8.50</p>
  <ul><li>kitchen</li><li>gift</li></ul>
</article>
```

Render the price with two decimals. When there are no tags, don't render the `<ul>` at all. The app already renders two cards.

## Objective
Write a component with props, a default value and conditional rendering.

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
  <script type="text/jsx" src="App.jsx"></script>
</body>
</html>
```
```jsx file=App.jsx
import { createRoot } from "react-dom/client";

function ProductCard(props) {
  return <article>TODO</article>;
}

createRoot(document.getElementById("root")).render(
  <>
    <ProductCard name="Mug" price={8.5} tags={["kitchen", "gift"]} />
    <ProductCard name="Pen" price={1.2} />
  </>
);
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
  <script type="text/jsx" src="App.jsx"></script>
</body>
</html>
```
```jsx file=App.jsx
import { createRoot } from "react-dom/client";

function ProductCard({ name, price, tags = [] }) {
  return (
    <article className="product">
      <h2>{name}</h2>
      <p className="price">€{price.toFixed(2)}</p>
      {tags.length > 0 && <ul>{tags.map(tag => <li key={tag}>{tag}</li>)}</ul>}
    </article>
  );
}

createRoot(document.getElementById("root")).render(
  <>
    <ProductCard name="Mug" price={8.5} tags={["kitchen", "gift"]} />
    <ProductCard name="Pen" price={1.2} />
  </>
);
```

## Explanation
Destructuring props with `tags = []` gives a default, so `tags.length` is always safe. `cond && <ul>…</ul>` renders the list only when there are tags, and `toFixed(2)` formats the price.

## Hints
1. Destructure: `function ProductCard({ name, price, tags = [] })`.
2. Use `className="product"` and `className="price"`.
3. `{tags.length > 0 && <ul>…</ul>}` and `price.toFixed(2)`.

## Tests
```test name="Two cards with names"
document.querySelectorAll("article.product").length === 2 && document.querySelector("article.product h2").textContent === "Mug"
```
```test name="Prices have two decimals"
[...document.querySelectorAll(".price")].map(p => p.textContent).join() === "€8.50,€1.20"
```
```test name="Tags only when present"
document.querySelectorAll("article.product")[0].querySelectorAll("li").length === 2 && document.querySelectorAll("article.product")[1].querySelector("ul") === null
```
