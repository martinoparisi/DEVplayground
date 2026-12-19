## Due tipi di componenti

Nell'App Router, i componenti sono per default **Server Component**: girano solo sul server (in fase di build o a ogni richiesta), possono essere `async`, possono leggere direttamente database e segreti, e non inviano **nessun JavaScript** al browser — solo il risultato mostrato.

Quando un componente ha bisogno di interattività — stato, effetti, gestori di eventi, API del browser — ne marchi il file con `"use client"`. A quel punto viene inviato anche al browser e «idratato».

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

## Regole pratiche

| Serve | Tipo di componente |
|-------|----------------|
| scaricare dati, leggere file/DB, usare segreti | Server |
| dipendenze grandi che servono solo per il render (parser markdown, libreria di date) | Server |
| `useState`, `useEffect`, `onClick`, `window`, `localStorage` | Client |
| context provider, animazioni | Client |

Spingi `"use client"` il più **in basso** possibile nell'albero: tieni pagine e layout sul server e rendi client component solo le foglie interattive. Le props passate dai server component ai client component devono essere serializzabili (dati semplici, non funzioni o istanze di classi).

## Vedere la divisione

Ecco la stessa idea in esecuzione nell'anteprima: la lista sono dati semplici mostrati una volta (ciò che invierebbe un Server Component), e solo il pulsante è interattivo:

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
? Quali componenti hanno bisogno della direttiva `"use client"`?
+ Una casella di ricerca che filtra i risultati mentre scrivi con useState
+ Un interruttore del tema che scrive in localStorage
- Una pagina che legge i post del blog dal database e li mostra
- Un footer con link statici
> Solo stato, effetti, gestori di eventi e API del browser richiedono client component.
```

```quiz id=next-comp-q2 type=single skill=next-components
? Perché tenere il caricamento dei dati nei Server Component?
+ Segreti e accesso al database restano sul server e al browser arriva meno JavaScript
- I Server Component possono usare useEffect
- I Client Component non possono mostrare liste
> I Server Component girano dove stanno i dati e inviano solo HTML/output serializzato.
```

```exercise
next-ex-product-page
```

> [!SUMMARY]
> - I componenti sono per default Server Component: async, accesso ai dati, zero JS sul client.
> - `"use client"` marca i componenti interattivi; tienili piccoli e in basso nell'albero.
> - Le props dal server al client devono essere serializzabili.
