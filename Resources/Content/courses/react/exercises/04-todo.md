---
id: react-ex-todo
title: Todo list with a controlled form
kind: project
difficulty: intermediate
runtime: web
lesson: react-forms
skills: react-forms, react-state
---
## Description
Complete the todo app:

- a form with an `<input name="title">` (controlled) and a submit button; submitting adds a todo (ignore blank titles) and clears the input;
- each todo is an `<li>` inside `<ul class="todos">`; clicking an `<li>` toggles it, and done items have the class `done`;
- a `<p class="remaining">` shows `N left` (todos not done).

## Objective
Combine controlled inputs, list rendering with keys, and immutable state updates.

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
import { useState } from "react";
import { createRoot } from "react-dom/client";

function TodoApp() {
  const [todos, setTodos] = useState([]);
  return (
    <form>
      <input name="title" />
      <button>Add</button>
      <ul className="todos"></ul>
    </form>
  );
}

createRoot(document.getElementById("root")).render(<TodoApp />);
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

function TodoApp() {
  const [todos, setTodos] = useState([]);
  const [title, setTitle] = useState("");

  function add(event) {
    event.preventDefault();
    if (!title.trim()) return;
    setTodos([...todos, { id: crypto.randomUUID(), title: title.trim(), done: false }]);
    setTitle("");
  }

  function toggle(id) {
    setTodos(todos.map(t => (t.id === id ? { ...t, done: !t.done } : t)));
  }

  return (
    <>
      <form onSubmit={add}>
        <input name="title" value={title} onChange={e => setTitle(e.target.value)} />
        <button>Add</button>
      </form>
      <ul className="todos">
        {todos.map(t => (
          <li key={t.id} className={t.done ? "done" : ""} onClick={() => toggle(t.id)}>{t.title}</li>
        ))}
      </ul>
      <p className="remaining">{todos.filter(t => !t.done).length} left</p>
    </>
  );
}

createRoot(document.getElementById("root")).render(<TodoApp />);
```

## Explanation
The input is controlled by `title`. Adding builds a new array with spread; toggling uses `map` to replace one item with an updated copy. The remaining count is derived during render.

## Hints
1. Keep `title` in state and wire `value`/`onChange` on the input.
2. `onSubmit`: `preventDefault()`, ignore blank titles, add, then `setTitle("")`.
3. Toggle with `todos.map(t => t.id === id ? { ...t, done: !t.done } : t)`.

## Tests
```test name="Adds todos and clears the input"
(async () => {
  const input = document.querySelector("input[name=title]");
  const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value").set;
  const type = async text => { setter.call(input, text); input.dispatchEvent(new Event("input", { bubbles: true })); await new Promise(r => setTimeout(r, 20)); };
  const submit = async () => { input.form.requestSubmit(); await new Promise(r => setTimeout(r, 30)); };
  await type("Learn hooks"); await submit();
  await type("   "); await submit();
  await type("Write tests"); await submit();
  const items = [...document.querySelectorAll("ul.todos li")].map(li => li.textContent);
  return items.join("|") === "Learn hooks|Write tests" && input.value === "" && document.querySelector(".remaining").textContent === "2 left";
})()
```
```test name="Clicking toggles done"
(async () => {
  const li = document.querySelector("ul.todos li");
  li.click(); await new Promise(r => setTimeout(r, 30));
  const done = document.querySelector("ul.todos li").classList.contains("done") && document.querySelector(".remaining").textContent === "1 left";
  document.querySelector("ul.todos li").click(); await new Promise(r => setTimeout(r, 30));
  return done && document.querySelector(".remaining").textContent === "2 left";
})()
```
