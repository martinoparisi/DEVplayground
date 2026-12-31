## Liste e key

Mostra le liste con `array.map`, dando a ogni elemento una `key` stabile così React può capire quale elemento è quale tra un render e l'altro. Usa un id preso dai tuoi dati; l'indice dell'array è sicuro solo per le liste che non cambiano mai ordine.

## Form controllati

In un input **controllato**, lo stato di React è l'unica fonte di verità: l'input mostra `value={state}` e ogni tasto chiama `onChange` per aggiornarlo. Questo rende banali validazione e azzeramento.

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

## Sollevare lo stato

Sia `SignupForm` sia l'elenco dei membri hanno bisogno dei membri. Nessuno dei due li possiede: li possiede il loro **genitore comune più vicino** (`App`), che passa verso il basso i dati (`members`) e le callback (`onSignup`). Questo schema del «sollevare lo stato» mantiene un'unica fonte di verità ed è il modo in cui la maggior parte delle app React condivide i dati prima di ricorrere a una libreria di stato.

```quiz id=react-forms-q1 type=single skill=react-forms
? Che cosa rende «controllato» un `<input>`?
+ Il suo `value` viene dallo stato e `onChange` aggiorna quello stato
- Ha un attributo `name`
- Si trova dentro un `<form>`
- Usa `defaultValue`
> Con `value` + `onChange`, lo stato di React corrisponde sempre a ciò che viene mostrato.
```

```quiz id=react-forms-q2 type=single skill=react-forms
? Due componenti fratelli hanno bisogno della stessa lista. Dove dovrebbe stare lo stato della lista?
+ Nel loro genitore comune più vicino, passato giù come props
- Duplicato in entrambi i fratelli
- In una variabile globale fuori da React
- Nel primo fratello che viene mostrato
> Sollevare lo stato mantiene un'unica fonte di verità.
```

```exercise
react-ex-todo
```

> [!SUMMARY]
> - `items.map(item => <Item key={item.id} … />)` mostra le liste; le key devono essere stabili.
> - Input controllati: `value` + `onChange`; chiama `preventDefault()` in `onSubmit`.
> - Lo stato condiviso sta nel genitore comune più vicino e scende con le callback.
