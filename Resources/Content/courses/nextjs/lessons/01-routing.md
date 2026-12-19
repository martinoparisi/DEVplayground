## A React framework

React renders components; it doesn't decide how URLs map to pages, how data is loaded on the server, or how the app is bundled. **Next.js** adds those pieces: file-based routing, server rendering, data fetching, API endpoints and an optimizing build. Most new React apps start with it.

## Folders are routes

In the **App Router**, every folder inside `app/` is a URL segment, and a `page.tsx` file makes that segment visible:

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

Special files add behaviour to a segment: `layout.tsx` (persistent UI around child pages), `loading.tsx` (shown while the page loads), `error.tsx` (error boundary), `not-found.tsx`.

```tsx norun
// app/blog/[slug]/page.tsx
export default async function BlogPost({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  return <h1>Post: {slug}</h1>;
}
```

## Layouts nest

A layout receives the page (or the nested layout) as `children` and stays mounted while the user navigates between its child routes — so a sidebar keeps its scroll position and state.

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

`<Link>` navigates on the client without a full page reload and prefetches the target route.

## How matching works

Static segments win over dynamic ones, and a dynamic segment captures exactly one part of the path, while a catch-all `[...name]` captures the rest. You'll implement this matching yourself in the exercise — it's a good way to really understand the conventions.

```quiz id=next-route-q1 type=single skill=next-routing
? Which file renders the URL `/docs/getting-started`?
+ `app/docs/[topic]/page.tsx`
- `app/docs/page.tsx`
- `app/[docs]/getting-started.tsx`
- `pages/docs.tsx` in the App Router
> A dynamic segment folder `[topic]` matches one path segment; the file must be called page.tsx.
```

```quiz id=next-route-q2 type=truefalse skill=next-routing
? A layout is re-created (losing its state) every time the user navigates between two of its child pages.
= false
> Layouts are preserved across navigations between their children; only the page part changes.
```

```exercise
next-ex-match-route
```

> [!SUMMARY]
> - `app/` folders are URL segments; `page.tsx` makes a route public.
> - `[param]` captures one segment, `[...rest]` the remainder; route groups `(name)` don't appear in URLs.
> - Layouts wrap and persist around child routes; `<Link>` navigates client-side.
