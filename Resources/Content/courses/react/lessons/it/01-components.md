## La UI come funzione dei dati

React descrive un'interfaccia come un albero di **componenti**. Un componente è una funzione JavaScript che riceve dei dati (**props**) e restituisce **JSX** — una sintassi simile all'HTML che viene compilata in chiamate a `React.createElement`. Quando i dati cambiano, React riesegue la funzione e aggiorna solo le parti della pagina che sono diverse.

Premi **Anteprima**: React e il compilatore JSX sono inclusi in Dev Playground (`dplib://`), quindi funziona anche offline.

```html
<div id="root"></div>
<script src="dplib://react.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { createRoot } from "react-dom/client";

  function Badge({ label, color = "teal" }) {
    return <span style={{ background: color, color: "white", padding: "2px 8px", borderRadius: 8 }}>{label}</span>;
  }

  function Profile({ name, role, skills }) {
    return (
      <article>
        <h2>{name}</h2>
        <p>{role.toUpperCase()}</p>
        <p>{skills.length} skills: {skills.map(s => <Badge key={s} label={s} />)}</p>
      </article>
    );
  }

  createRoot(document.getElementById("root")).render(
    <>
      <Profile name="Ada Lovelace" role="mathematician" skills={["math", "poetry"]} />
      <Profile name="Grace Hopper" role="admiral" skills={["COBOL", "compilers", "teaching"]} />
    </>
  );
</script>
```

## Le regole del JSX

- Il nome di un componente inizia con una lettera maiuscola (`Profile`), i tag HTML sono in minuscolo (`article`).
- Le parentesi graffe incorporano **espressioni** JavaScript: `{name}`, `{skills.length}`, `{cond ? <A/> : <B/>}`.
- Gli attributi usano il camelCase: `className` invece di `class`, `onClick`, `htmlFor`. `style` accetta un oggetto.
- Un componente restituisce **un solo** elemento radice; `<>…</>` (un Fragment) raggruppa elementi fratelli senza un `div` in più.

## Le props scendono verso il basso

Le props sono gli input del componente. Sono **di sola lettura**: un componente non modifica mai le sue props, si limita a mostrarle. I valori predefiniti vengono dalla destrutturazione (`color = "teal"`). La prop speciale `children` contiene ciò che è annidato tra i tag del componente:

```jsx norun
function Card({ title, children }) {
  return <section className="card"><h3>{title}</h3>{children}</section>;
}
// <Card title="Tip"><p>Keep components small.</p></Card>
```

```quiz id=react-comp-q1 type=single skill=react-components
? Quale attributo JSX imposta una classe CSS?
+ `className="card"`
- `class="card"`
- `css="card"`
- `style="card"`
> `class` è una parola riservata in JavaScript, quindi JSX usa `className`.
```

```quiz id=react-comp-q2 type=truefalse skill=react-components
? Un componente può cambiare il valore di una delle sue props, per esempio `props.count++`.
= false
> Le props sono di sola lettura; un componente che ha bisogno di dati che cambiano li tiene nello stato.
```

```exercise
react-ex-product-card
```

> [!SUMMARY]
> - I componenti sono funzioni: props in ingresso, JSX in uscita.
> - `{}` incorpora espressioni; gli attributi sono in camelCase; un solo elemento radice (o un Fragment).
> - Le props sono di sola lettura e passano dal genitore al figlio; `children` contiene il contenuto annidato.
