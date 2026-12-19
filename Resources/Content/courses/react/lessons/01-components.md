## UI as a function of data

React describes an interface as a tree of **components**. A component is a JavaScript function that receives data (**props**) and returns **JSX** — HTML-like syntax that compiles to `React.createElement` calls. When data changes, React re-runs the function and updates only the parts of the page that differ.

Press **Preview**: React and the JSX compiler are bundled with Dev Playground (`dplib://`), so this works offline.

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

## JSX rules

- A component name starts with a capital letter (`Profile`), HTML tags are lower-case (`article`).
- Curly braces embed JavaScript **expressions**: `{name}`, `{skills.length}`, `{cond ? <A/> : <B/>}`.
- Attributes use camelCase: `className` instead of `class`, `onClick`, `htmlFor`. `style` takes an object.
- A component returns **one** root element; `<>…</>` (a Fragment) groups siblings without an extra `div`.

## Props flow down

Props are the component's inputs. They are **read-only**: a component never modifies its props, it just renders them. Default values come from destructuring (`color = "teal"`). The special `children` prop holds whatever is nested inside the component's tags:

```jsx norun
function Card({ title, children }) {
  return <section className="card"><h3>{title}</h3>{children}</section>;
}
// <Card title="Tip"><p>Keep components small.</p></Card>
```

```quiz id=react-comp-q1 type=single skill=react-components
? Which JSX attribute sets a CSS class?
+ `className="card"`
- `class="card"`
- `css="card"`
- `style="card"`
> `class` is a reserved word in JavaScript, so JSX uses `className`.
```

```quiz id=react-comp-q2 type=truefalse skill=react-components
? A component may change the value of one of its props, for example `props.count++`.
= false
> Props are read-only; a component that needs changing data keeps it in state.
```

```exercise
react-ex-product-card
```

> [!SUMMARY]
> - Components are functions: props in, JSX out.
> - `{}` embeds expressions; attributes are camelCase; one root element (or a Fragment).
> - Props are read-only and flow from parent to child; `children` holds nested content.
