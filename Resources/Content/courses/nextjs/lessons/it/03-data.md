## Caricare i dati nei Server Component

Un Server Component può semplicemente essere `async` e fare `await` dei suoi dati. Niente `useEffect`, niente flag di caricamento nel componente: l'HTML arriva con i dati già dentro (e `loading.tsx` mostra un'alternativa mentre il server lavora).

```tsx norun
// app/users/[id]/page.tsx
export default async function UserPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const response = await fetch(`https://api.example.com/users/${id}`, { next: { revalidate: 60 } });
  if (!response.ok) notFound();                 // renders not-found.tsx
  const user = await response.json();
  return <h1>{user.name}</h1>;
}
```

## Cache e rivalidazione

Next.js decide per ogni route se può essere **statica** (mostrata una volta in fase di build, servita da una CDN) o **dinamica** (mostrata a ogni richiesta):

- `fetch(url, { cache: "force-cache" })` — mette in cache la risposta; la pagina può essere statica.
- `fetch(url, { next: { revalidate: 60 } })` — statica, ma rigenerata in background al massimo ogni 60 s (Incremental Static Regeneration).
- `fetch(url, { cache: "no-store" })`, leggere `cookies()`/`headers()` — dinamica, mostrata a ogni richiesta.
- `generateStaticParams()` elenca quali pagine `[slug]` pre-generare in fase di build.

## Route Handler: la tua API

Un file `route.ts` definisce endpoint HTTP usando gli oggetti `Request` e `Response` dello **standard Web** — gli stessi oggetti che `fetch` usa nel browser e in Node. Questo significa che qui puoi eseguire direttamente in Node il codice dei gestori:

```js
// app/api/todos/route.ts would export these two functions
const todos = [{ id: 1, title: "Learn Route Handlers", done: false }];

export async function GET(request) {
  const url = new URL(request.url);
  const done = url.searchParams.get("done");
  const list = done === null ? todos : todos.filter(t => String(t.done) === done);
  return Response.json(list);
}

export async function POST(request) {
  const body = await request.json().catch(() => null);
  if (!body || typeof body.title !== "string" || !body.title.trim()) {
    return Response.json({ error: "title is required" }, { status: 400 });
  }
  const todo = { id: todos.length + 1, title: body.title.trim(), done: false };
  todos.push(todo);
  return Response.json(todo, { status: 201 });
}

// What Next.js does for you on each request:
const show = async response => console.log(response.status, JSON.stringify(await response.json()));
await show(await POST(new Request("http://localhost/api/todos", { method: "POST", body: JSON.stringify({ title: "Ship it" }) })));
await show(await POST(new Request("http://localhost/api/todos", { method: "POST", body: "nope" })));
await show(await GET(new Request("http://localhost/api/todos?done=false")));
```

I segmenti dinamici funzionano anche nei gestori: `app/api/todos/[id]/route.ts` riceve `{ params }` come secondo argomento.

> [!TIP] Server Action
> Per i form dentro la tua app, Next.js offre anche le **Server Action** (funzioni `"use server"` chiamate direttamente dai form). I Route Handler sono la scelta per le API pubbliche, i webhook e tutto ciò che viene chiamato dall'esterno.

```quiz id=next-data-q1 type=single skill=next-data
? Una pagina di prodotto mostra prezzi che cambiano qualche volta al giorno. Quale opzione di fetch è più adatta?
+ `{ next: { revalidate: 3600 } }`
- `{ cache: "no-store" }` a ogni richiesta
- Caricare i dati in un Client Component con useEffect
- Scrivere i prezzi a mano nel codice
> La rivalidazione mantiene la pagina statica e veloce aggiornandola periodicamente.
```

```quiz id=next-data-q2 type=truefalse skill=next-data
? I Route Handler ricevono e restituiscono gli stessi oggetti Request/Response usati da `fetch`.
= true
> Sono costruiti sugli standard Web, quindi il codice è portabile su altri runtime.
```

```exercise
next-ex-route-handler
```

> [!SUMMARY]
> - I Server Component async caricano direttamente i dati; `loading.tsx` copre l'attesa.
> - Le opzioni di cache decidono tra rendering statico e dinamico; `revalidate` aggiorna le pagine statiche.
> - `route.ts` esporta funzioni GET/POST/… che usano Request/Response del Web.
