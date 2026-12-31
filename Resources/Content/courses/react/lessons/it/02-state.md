## Componenti che ricordano

Le props arrivano dall'esterno. I dati che un componente possiede e cambia nel tempo sono lo **stato**, creato con l'hook `useState`. Chiamare il setter programma un nuovo render con il nuovo valore.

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

Ogni `Counter` ha il **proprio** stato. `setCount(c => c + step)` (una *funzione di aggiornamento*) è la scelta più sicura quando il nuovo valore dipende dal vecchio.

## Eventi

I gestori di eventi sono funzioni passate come props: `onClick`, `onChange`, `onSubmit`, `onKeyDown`… Passa la funzione, non chiamarla: `onClick={handle}` oppure `onClick={() => handle(id)}`, mai `onClick={handle()}`.

## Aggiorna lo stato in modo immutabile

React decide se rifare il render confrontando il vecchio e il nuovo stato **per riferimento**. Modificare un array o un oggetto sul posto mantiene lo stesso riferimento, quindi non si aggiorna nulla. Crea sempre valori nuovi:

```js norun
setItems([...items, newItem]);                                 // add
setItems(items.filter(item => item.id !== id));                // remove
setItems(items.map(item => item.id === id ? { ...item, done: !item.done } : item));  // update
setUser({ ...user, email: "new@example.com" });                // change one field
```

## Valori derivati

Non memorizzare ciò che puoi calcolare. Se hai `items`, il numero di elementi completati è `items.filter(i => i.done).length` calcolato durante il render — non un secondo pezzo di stato che può andare fuori sincrono.

```quiz id=react-state-q1 type=single skill=react-state
? Perché `items.push(x); setItems(items);` non aggiorna lo schermo in modo affidabile?
+ Il riferimento all'array non è cambiato, quindi React vede «nessuna modifica»
- push non è ammesso nella modalità strict di JavaScript
- setItems accetta solo numeri
> Crea un nuovo array: `setItems([...items, x])`.
```

```quiz id=react-state-q2 type=multiple skill=react-state
? Quali gestori sono scritti correttamente?
+ `onClick={() => remove(id)}`
+ `onClick={reset}`
- `onClick={remove(id)}`
- `onClick="reset()"`
> Passa una funzione; `remove(id)` verrebbe eseguita durante il render, e in JSX le stringhe non sono gestori.
```

```exercise
react-ex-like-button
```

> [!SUMMARY]
> - `const [value, setValue] = useState(initial)` dà memoria a un componente.
> - Passa funzioni alle props degli eventi; usa le funzioni di aggiornamento quando il nuovo stato dipende dal vecchio.
> - Non modificare mai lo stato: copia array e oggetti con spread, `map` e `filter`.
