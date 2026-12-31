---
id: react-ex-like-button
title: Like button with state
kind: write
difficulty: beginner
runtime: web
lesson: react-state
skills: react-state
---
## Description
Build a `LikeButton` component: a `<button>` showing `♡ 0`. Clicking it toggles between liked (`♥ 1`) and not liked (`♡ 0`), starting from the `initialLikes` prop (default 0). When liked, the button has the class `liked`.

So with `initialLikes={41}` the button shows `♡ 41`, after one click `♥ 42`, after a second click `♡ 41` again.

## Objective
Hold state with useState and update it from an event handler.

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

function LikeButton({ initialLikes = 0 }) {
  let liked = false;
  return <button onClick={() => { liked = !liked; }}>♡ {initialLikes}</button>;
}

createRoot(document.getElementById("root")).render(<LikeButton initialLikes={41} />);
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
import { useState } from "react";
import { createRoot } from "react-dom/client";

function LikeButton({ initialLikes = 0 }) {
  const [liked, setLiked] = useState(false);
  const count = initialLikes + (liked ? 1 : 0);
  return (
    <button className={liked ? "liked" : ""} onClick={() => setLiked(l => !l)}>
      {liked ? "♥" : "♡"} {count}
    </button>
  );
}

createRoot(document.getElementById("root")).render(<LikeButton initialLikes={41} />);
```

## Explanation
A plain variable is reset on every render and changing it doesn't re-render. `useState` keeps the value between renders and the setter triggers a new render. The count is **derived** from `liked` instead of being stored separately.

## Hints
1. `const [liked, setLiked] = useState(false);`
2. Compute `initialLikes + (liked ? 1 : 0)` during render.
3. Toggle with `setLiked(l => !l)` and set `className` conditionally.

## Tests
```test name="Initial state"
document.querySelector("button").textContent.replace(/\s+/g, " ").trim() === "♡ 41" && !document.querySelector("button").classList.contains("liked")
```
```test name="Click toggles"
(async () => {
  const b = () => document.querySelector("button");
  b().click(); await new Promise(r => setTimeout(r, 30));
  const liked = b().textContent.replace(/\s+/g, " ").trim() === "♥ 42" && b().classList.contains("liked");
  b().click(); await new Promise(r => setTimeout(r, 30));
  return liked && b().textContent.replace(/\s+/g, " ").trim() === "♡ 41";
})()
```
