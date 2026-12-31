## Fetching in Server Components

A Server Component can simply be `async` and `await` its data. No `useEffect`, no loading flags in the component: the HTML arrives with the data already in it (and `loading.tsx` shows a fallback while the server works).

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

## Caching and revalidation

Next.js decides per route whether it can be **static** (rendered once at build time, served from a CDN) or **dynamic** (rendered per request):

- `fetch(url, { cache: "force-cache" })` — cache the response; the page can be static.
- `fetch(url, { next: { revalidate: 60 } })` — static, but regenerated in the background at most every 60 s (Incremental Static Regeneration).
- `fetch(url, { cache: "no-store" })`, reading `cookies()`/`headers()` — dynamic, rendered per request.
- `generateStaticParams()` lists which `[slug]` pages to pre-render at build time.

## Route Handlers: your API

A `route.ts` file defines HTTP endpoints using the **Web standard** `Request` and `Response` objects — the same objects `fetch` uses in the browser and in Node. That means you can run handler code directly in Node here:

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

Dynamic segments work in handlers too: `app/api/todos/[id]/route.ts` receives `{ params }` as the second argument.

> [!TIP] Server Actions
> For forms inside your own app, Next.js also offers **Server Actions** (`"use server"` functions called directly from forms). Route Handlers are the choice for public APIs, webhooks and anything called from outside.

```quiz id=next-data-q1 type=single skill=next-data
? A product page shows prices that change a few times a day. Which fetch option fits best?
+ `{ next: { revalidate: 3600 } }`
- `{ cache: "no-store" }` on every request
- Fetching in a Client Component with useEffect
- Hard-coding the prices
> Revalidation keeps the page static and fast while refreshing it periodically.
```

```quiz id=next-data-q2 type=truefalse skill=next-data
? Route Handlers receive and return the same Request/Response objects used by `fetch`.
= true
> They're built on Web standards, so the code is portable to other runtimes.
```

```exercise
next-ex-route-handler
```

> [!SUMMARY]
> - Async Server Components fetch data directly; `loading.tsx` covers the wait.
> - Caching options decide static vs dynamic rendering; `revalidate` refreshes static pages.
> - `route.ts` exports GET/POST/… functions using Web Request/Response.
