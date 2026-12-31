---
id: react-ex-user-list
title: Users from an API
kind: write
difficulty: intermediate
runtime: web
lesson: react-effects
skills: react-effects
---
## Description
Fetch the users from the practice API (`${PRACTICE_API}/users`) when the component mounts and render them as a list:

- while loading, show `<p class="loading">Loading…</p>`;
- then render `<ul class="users">` with one `<li>` per user containing `name (city)`, sorted by name;
- if the request fails, show `<p class="error">` with the message.

## Objective
Fetch data in useEffect and manage loading/error/success state.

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

function Users() {
  const [users, setUsers] = useState([]);
  return <ul className="users">{users.map(u => <li key={u.id}>{u.name}</li>)}</ul>;
}

createRoot(document.getElementById("root")).render(<Users />);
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
import { useEffect, useState } from "react";
import { createRoot } from "react-dom/client";

function Users() {
  const [users, setUsers] = useState([]);
  const [status, setStatus] = useState("loading");

  useEffect(() => {
    let ignore = false;
    fetch(`${PRACTICE_API}/users`)
      .then(response => {
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        return response.json();
      })
      .then(data => {
        if (ignore) return;
        setUsers([...data].sort((a, b) => a.name.localeCompare(b.name)));
        setStatus("ready");
      })
      .catch(error => { if (!ignore) setStatus(error.message); });
    return () => { ignore = true; };
  }, []);

  if (status === "loading") return <p className="loading">Loading…</p>;
  if (status !== "ready") return <p className="error">{status}</p>;
  return <ul className="users">{users.map(u => <li key={u.id}>{u.name} ({u.city})</li>)}</ul>;
}

createRoot(document.getElementById("root")).render(<Users />);
```

## Explanation
The effect runs once (`[]`) after the first render. Until the data arrives the component shows the loading paragraph; then it stores the sorted users and switches to the list. The `ignore` flag avoids updating state after the component is gone.

## Hints
1. Add `const [status, setStatus] = useState("loading")`.
2. In `useEffect(() => { … }, [])`, call `fetch(\`${PRACTICE_API}/users\`)` and `.json()`.
3. Sort a copy with `[...data].sort((a, b) => a.name.localeCompare(b.name))`.

## Tests
```test name="Shows the users sorted by name"
new Promise(resolve => {
  const check = () => document.querySelectorAll("ul.users li").length === 5;
  const started = Date.now();
  const tick = () => check() || Date.now() - started > 3000 ? resolve(check()) : setTimeout(tick, 50);
  tick();
}).then(ok => ok && document.querySelector("ul.users li").textContent === "Ada Lovelace (London)" && document.querySelectorAll("ul.users li")[4].textContent.startsWith("Margaret"))
```
```test name="No loading message after data arrives"
new Promise(r => setTimeout(r, 300)).then(() => document.querySelector(".loading") === null && document.querySelector(".error") === null)
```
