## Un framework per React

React mostra i componenti; non decide come gli URL corrispondono alle pagine, come vengono caricati i dati sul server o come viene impacchettata l'app. **Next.js** aggiunge questi pezzi: routing basato sui file, rendering sul server, caricamento dei dati, endpoint API e una build ottimizzata. La maggior parte delle nuove app React parte da lì.

## Le cartelle sono route

Nell'**App Router**, ogni cartella dentro `app/` è un segmento dell'URL, e un file `page.tsx` rende visibile quel segmento:

```text norun
app/
├── layout.tsx            → wraps every page (html, body, nav)
├── page.tsx              → /
├── about/page.tsx        → /about
├── blog/
│   ├── page.tsx          → /blog
│   └── [slug]/page.tsx   → /blog/hello-world  (params.slug = "hello-world")
├── shop/[...path]/page.tsx → /shop/a/b/c       (params.path = ["a", "b", "c"])
└── (marketing)/pricing/page.tsx → /pricing     (a "route group": folder name not in the URL)
```

Alcuni file speciali aggiungono comportamenti a un segmento: `layout.tsx` (UI persistente attorno alle pagine figlie), `loading.tsx` (mostrato mentre la pagina si carica), `error.tsx` (error boundary), `not-found.tsx`.

```tsx norun
// app/blog/[slug]/page.tsx
export default async function BlogPost({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  return <h1>Post: {slug}</h1>;
}
```

## I layout si annidano

Un layout riceve la pagina (o il layout annidato) come `children` e resta montato mentre l'utente naviga tra le sue route figlie — così una barra laterale mantiene la posizione di scorrimento e lo stato.

```tsx norun
// app/layout.tsx
import Link from "next/link";

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <nav><Link href="/">Home</Link> <Link href="/blog">Blog</Link></nav>
        <main>{children}</main>
      </body>
    </html>
  );
}
```

`<Link>` naviga sul client senza ricaricare l'intera pagina e precarica la route di destinazione.

## Come funziona la corrispondenza

I segmenti statici vincono su quelli dinamici, e un segmento dinamico cattura esattamente una parte del percorso, mentre un catch-all `[...name]` cattura il resto. Nell'esercizio implementerai da solo questa corrispondenza — un buon modo per capire davvero le convenzioni.

```quiz id=next-route-q1 type=single skill=next-routing
? Quale file mostra l'URL `/docs/getting-started`?
+ `app/docs/[topic]/page.tsx`
- `app/docs/page.tsx`
- `app/[docs]/getting-started.tsx`
- `pages/docs.tsx` nell'App Router
> Una cartella con segmento dinamico `[topic]` corrisponde a un segmento del percorso; il file deve chiamarsi page.tsx.
```

```quiz id=next-route-q2 type=truefalse skill=next-routing
? Un layout viene ricreato (perdendo il suo stato) ogni volta che l'utente naviga tra due delle sue pagine figlie.
= false
> I layout vengono mantenuti durante le navigazioni tra i loro figli; cambia solo la parte della pagina.
```

```exercise
next-ex-match-route
```

> [!SUMMARY]
> - Le cartelle di `app/` sono segmenti dell'URL; `page.tsx` rende pubblica una route.
> - `[param]` cattura un segmento, `[...rest]` il resto; i gruppi di route `(nome)` non compaiono negli URL.
> - I layout avvolgono le route figlie e persistono attorno a esse; `<Link>` naviga lato client.
