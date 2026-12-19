## Side effects

Rendering must be **pure**: given the same props and state, a component returns the same JSX and does nothing else. Work that reaches outside — fetching data, timers, subscriptions, changing `document.title` — goes into `useEffect`, which runs **after** React has updated the screen.

```js norun
useEffect(() => {
  // effect
  return () => { /* cleanup */ };
}, [dependencies]);
```

- `[]` — run once after the first render (and clean up when the component disappears).
- `[userId]` — run again whenever `userId` changes (after cleaning up the previous run).
- No array — run after every render (rarely what you want).

## Fetching data

This example loads users from Dev Playground's **practice API** (a local server; its address is in `PRACTICE_API`). Notice the three states every request has: loading, error, success.

```html
<div id="root"></div>
<script src="dplib://react.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useEffect, useState } from "react";
  import { createRoot } from "react-dom/client";

  function UserTodos({ userId }) {
    const [todos, setTodos] = useState([]);
    const [status, setStatus] = useState("loading");

    useEffect(() => {
      let ignore = false;                     // protects against out-of-order responses
      setStatus("loading");
      fetch(`${PRACTICE_API}/users/${userId}/todos`)
        .then(response => {
          if (!response.ok) throw new Error(`HTTP ${response.status}`);
          return response.json();
        })
        .then(data => { if (!ignore) { setTodos(data); setStatus("ready"); } })
        .catch(error => { if (!ignore) setStatus(error.message); });
      return () => { ignore = true; };        // cleanup when userId changes
    }, [userId]);

    if (status === "loading") return <p>Loading…</p>;
    if (status !== "ready") return <p role="alert">Error: {status}</p>;
    return <ul>{todos.map(t => <li key={t.id}>{t.completed ? "✅" : "⬜️"} {t.title}</li>)}</ul>;
  }

  function App() {
    const [userId, setUserId] = useState(1);
    return (
      <>
        <label>User <select value={userId} onChange={e => setUserId(Number(e.target.value))}>
          {[1, 2, 3, 4, 5].map(id => <option key={id} value={id}>{id}</option>)}
        </select></label>
        <UserTodos userId={userId} />
      </>
    );
  }

  createRoot(document.getElementById("root")).render(<App />);
</script>
```

The `ignore` flag matters: if the user switches quickly from user 1 to user 2, the response for user 1 might arrive last and overwrite the correct data.

## Timers and subscriptions

Anything you start in an effect you must stop in its cleanup, or it keeps running after the component is gone:

```js norun
useEffect(() => {
  const id = setInterval(() => setSeconds(s => s + 1), 1000);
  return () => clearInterval(id);
}, []);
```

> [!TIP] You might not need an effect
> Computing a value from props or state (filtering a list, formatting a date) is not an effect — do it during rendering.

```quiz id=react-eff-q1 type=single skill=react-effects
? An effect with dependencies `[query]` runs…
+ after the first render and again after every render where `query` changed
- only once
- before every render
- every time any state changes
> The dependency array lists the values the effect reads; it re-runs when they change.
```

```quiz id=react-eff-q2 type=truefalse skill=react-effects
? `setInterval` started in an effect should be cleared in the effect's cleanup function.
= true
> Otherwise the interval keeps firing after the component unmounts.
```

```exercise
react-ex-user-list
```

> [!SUMMARY]
> - Keep rendering pure; put side effects in `useEffect`.
> - The dependency array controls when effects re-run; the returned function cleans up.
> - Handle loading, error and success states, and ignore stale responses.
