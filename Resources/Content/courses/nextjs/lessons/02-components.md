## Two kinds of components

In the App Router, components are **Server Components** by default: they run only on the server (at build time or per request), can be `async`, can read databases and secrets directly, and send **no JavaScript** to the browser — just the rendered result.

When a component needs interactivity — state, effects, event handlers, browser APIs — you mark its file with `"use client"`. It is then also shipped to the browser and "hydrated".

```tsx norun
// app/products/page.tsx — a Server Component
import { AddToCart } from "./add-to-cart";

export default async function ProductsPage() {
  const products = await db.product.findMany();        // direct database access, never reaches the browser
  return (
    <ul>
      {products.map(p => (
        <li key={p.id}>
          {p.name} — €{p.price}
          <AddToCart productId={p.id} />                {/* a client island inside server-rendered HTML */}
        </li>
      ))}
    </ul>
  );
}
```

```tsx norun
// app/products/add-to-cart.tsx — a Client Component
"use client";
import { useState } from "react";

export function AddToCart({ productId }: { productId: string }) {
  const [added, setAdded] = useState(false);
  return <button onClick={() => setAdded(true)}>{added ? "Added ✓" : "Add to cart"}</button>;
}
```

## Rules of thumb

| Needs | Component type |
|-------|----------------|
| fetch data, read files/DB, use secrets | Server |
| large dependencies only needed to render (markdown parser, date library) | Server |
| `useState`, `useEffect`, `onClick`, `window`, `localStorage` | Client |
| context providers, animations | Client |

Push `"use client"` as far **down** the tree as possible: keep pages and layouts on the server and make only the interactive leaves client components. Props passed from server to client components must be serializable (plain data, not functions or class instances).

## Seeing the split

Here is the same idea running in the preview: the list is plain data rendered once (what a Server Component would send), and only the button is interactive:

```html
<div id="root"></div>
<script src="dplib://react.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useState } from "react";
  import { createRoot } from "react-dom/client";

  // Would live in "use client" file
  function AddToCart({ name }) {
    const [count, setCount] = useState(0);
    return <button onClick={() => setCount(c => c + 1)}>Add {name} {count > 0 && `(${count})`}</button>;
  }

  // Would be an async Server Component that queried a database
  function ProductsPage({ products }) {
    return <ul>{products.map(p => <li key={p.id}>{p.name} — €{p.price.toFixed(2)} <AddToCart name={p.name} /></li>)}</ul>;
  }

  const productsFromServer = [{ id: 1, name: "Mug", price: 8.5 }, { id: 2, name: "Notebook", price: 4 }];
  createRoot(document.getElementById("root")).render(<ProductsPage products={productsFromServer} />);
</script>
```

```quiz id=next-comp-q1 type=multiple skill=next-components
? Which components need the `"use client"` directive?
+ A search box that filters results as you type with useState
+ A theme toggle that writes to localStorage
- A page that reads blog posts from the database and renders them
- A footer with static links
> Only state, effects, event handlers and browser APIs require client components.
```

```quiz id=next-comp-q2 type=single skill=next-components
? Why keep data fetching in Server Components?
+ Secrets and database access stay on the server and less JavaScript is sent to the browser
- Server Components can use useEffect
- Client Components cannot render lists
> Server Components run where the data is and ship only HTML/serialized output.
```

```exercise
next-ex-product-page
```

> [!SUMMARY]
> - Components are Server Components by default: async, data access, zero client JS.
> - `"use client"` marks interactive components; keep them small and low in the tree.
> - Server → client props must be serializable.
