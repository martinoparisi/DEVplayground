## Lists and keys

Render lists with `array.map`, giving each element a stable `key` so React can tell which item is which between renders. Use an id from your data; the array index is only safe for lists that never reorder.

## Controlled forms

In a **controlled** input, React state is the single source of truth: the input shows `value={state}` and every keystroke calls `onChange` to update it. That makes validation and resetting trivial.

```html
<div id="root"></div>
<script src="dplib://react.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useState } from "react";
  import { createRoot } from "react-dom/client";

  function SignupForm({ onSignup }) {
    const [email, setEmail] = useState("");
    const [agree, setAgree] = useState(false);
    const emailValid = /^[^@\s]+@[^@\s]+\.[a-z]{2,}$/i.test(email);

    function submit(event) {
      event.preventDefault();                  // stop the browser from reloading the page
      if (!emailValid || !agree) return;
      onSignup(email);
      setEmail("");
      setAgree(false);
    }

    return (
      <form onSubmit={submit}>
        <input type="email" value={email} onChange={e => setEmail(e.target.value)} placeholder="you@example.com" />
        {email && !emailValid && <small style={{ color: "crimson" }}> invalid email</small>}
        <label><input type="checkbox" checked={agree} onChange={e => setAgree(e.target.checked)} /> I agree</label>
        <button disabled={!emailValid || !agree}>Sign up</button>
      </form>
    );
  }

  function App() {
    const [members, setMembers] = useState([]);     // state lifted to the common parent
    return (
      <>
        <SignupForm onSignup={email => setMembers(m => [...m, { id: Date.now(), email }])} />
        <p>{members.length} members</p>
        <ul>{members.map(m => <li key={m.id}>{m.email}</li>)}</ul>
      </>
    );
  }

  createRoot(document.getElementById("root")).render(<App />);
</script>
```

## Lifting state up

`SignupForm` and the members list both need the members. Neither owns them: their **closest common parent** (`App`) does, and passes down data (`members`) and callbacks (`onSignup`). This "lift state up" pattern keeps one source of truth and is how most React apps share data before reaching for a state library.

```quiz id=react-forms-q1 type=single skill=react-forms
? What makes an `<input>` "controlled"?
+ Its `value` comes from state and `onChange` updates that state
- It has a `name` attribute
- It is inside a `<form>`
- It uses `defaultValue`
> With `value` + `onChange`, React state always matches what's displayed.
```

```quiz id=react-forms-q2 type=single skill=react-forms
? Two sibling components need the same list. Where should the list state live?
+ In their closest common parent, passed down as props
- Duplicated in both siblings
- In a global variable outside React
- In the first sibling that renders
> Lifting state up keeps a single source of truth.
```

```exercise
react-ex-todo
```

> [!SUMMARY]
> - `items.map(item => <Item key={item.id} … />)` renders lists; keys must be stable.
> - Controlled inputs: `value` + `onChange`; call `preventDefault()` in `onSubmit`.
> - Shared state lives in the closest common parent and flows down with callbacks.
