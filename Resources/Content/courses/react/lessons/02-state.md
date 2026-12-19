## Components that remember

Props come from outside. Data that a component owns and changes over time is **state**, created with the `useState` hook. Calling the setter schedules a re-render with the new value.

```html
<div id="root"></div>
<script src="dplib://react.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useState } from "react";
  import { createRoot } from "react-dom/client";

  function Counter({ step = 1 }) {
    const [count, setCount] = useState(0);
    return (
      <div>
        <button onClick={() => setCount(count - step)}>−</button>
        <strong style={{ margin: "0 1rem" }}>{count}</strong>
        <button onClick={() => setCount(c => c + step)}>+</button>
        {count !== 0 && <button onClick={() => setCount(0)}>reset</button>}
      </div>
    );
  }

  createRoot(document.getElementById("root")).render(<><Counter /><Counter step={10} /></>);
</script>
```

Each `Counter` has its **own** state. `setCount(c => c + step)` (an *updater function*) is safest when the new value depends on the old one.

## Events

Event handlers are functions passed as props: `onClick`, `onChange`, `onSubmit`, `onKeyDown`… Pass the function, don't call it: `onClick={handle}` or `onClick={() => handle(id)}`, never `onClick={handle()}`.

## Update state immutably

React decides whether to re-render by comparing the old and new state **by reference**. Mutating an array or object in place keeps the same reference, so nothing updates. Always create new values:

```js norun
setItems([...items, newItem]);                                 // add
setItems(items.filter(item => item.id !== id));                // remove
setItems(items.map(item => item.id === id ? { ...item, done: !item.done } : item));  // update
setUser({ ...user, email: "new@example.com" });                // change one field
```

## Derived values

Don't store what you can compute. If you have `items`, the number of completed items is `items.filter(i => i.done).length` computed during render — not a second piece of state that can get out of sync.

```quiz id=react-state-q1 type=single skill=react-state
? Why doesn't `items.push(x); setItems(items);` update the screen reliably?
+ The array reference didn't change, so React sees "no change"
- push is not allowed in JavaScript strict mode
- setItems only accepts numbers
> Create a new array: `setItems([...items, x])`.
```

```quiz id=react-state-q2 type=multiple skill=react-state
? Which handlers are written correctly?
+ `onClick={() => remove(id)}`
+ `onClick={reset}`
- `onClick={remove(id)}`
- `onClick="reset()"`
> Pass a function; `remove(id)` would run during rendering, and strings aren't handlers in JSX.
```

```exercise
react-ex-like-button
```

> [!SUMMARY]
> - `const [value, setValue] = useState(initial)` gives a component memory.
> - Pass functions to event props; use updater functions when the new state depends on the old.
> - Never mutate state: copy arrays and objects with spread, `map` and `filter`.
