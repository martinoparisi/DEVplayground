## HTML first

Astro builds fast, content-focused sites — blogs, documentation, marketing pages, portfolios. Its key idea: render everything to **plain HTML at build time**, and send JavaScript only for the few components that really need interactivity (the "islands", lesson 4).

An `.astro` component has two parts: a **frontmatter** script between `---` fences (runs on the server, at build time) and an HTML-like **template**:

```astro norun
---
// src/components/Card.astro
interface Props {
  title: string;
  href: string;
  tags?: string[];
}
const { title, href, tags = [] } = Astro.props;
const slug = title.toLowerCase().replaceAll(" ", "-");
---
<article class="card" id={slug}>
  <h2><a href={href}>{title}</a></h2>
  <slot />                                  <!-- children go here -->
  {tags.length > 0 && <ul>{tags.map(tag => <li>{tag}</li>)}</ul>}
</article>

<style>
  /* scoped: only affects this component */
  .card { border: 1px solid #ddd; border-radius: 12px; padding: 1rem; }
</style>
```

Using it from a page looks like JSX:

```astro norun
---
import Card from "../components/Card.astro";
const posts = [{ title: "Hello Astro", href: "/blog/hello", tags: ["intro"] }];
---
<main>
  {posts.map(post => <Card {...post}><p>A first post.</p></Card>)}
</main>
```

## What reaches the browser

The build turns those components into static HTML with scoped CSS — no framework runtime. This is roughly what the visitor downloads (press **Preview**):

```html
<style>
  .card[data-astro-cid-x7] { border: 1px solid #ddd; border-radius: 12px; padding: 1rem; font-family: system-ui; margin: 1rem; }
</style>
<main>
  <article class="card" id="hello-astro" data-astro-cid-x7>
    <h2><a href="/blog/hello">Hello Astro</a></h2>
    <p>A first post.</p>
    <ul><li>intro</li></ul>
  </article>
</main>
```

The `data-astro-cid` attributes are how Astro scopes `<style>` to one component. Because there is no JavaScript to download, parse and run, such pages load and render very fast.

## Differences from JSX

- `class` (not `className`) and normal HTML attributes.
- Frontmatter code runs **once on the server**: no state, no event handlers in `.astro` files.
- `<slot />` (and named slots `<slot name="footer" />`) instead of `children`.
- You can use React, Vue, Svelte… components inside Astro pages when you need interactivity.

```quiz id=astro-comp-q1 type=single skill=astro-components
? Where does the code between the `---` fences of an .astro file run?
+ On the server, when the page is built (or rendered on request)
- In the browser after the page loads
- In a web worker
> Frontmatter is server-only; its output is HTML.
```

```quiz id=astro-comp-q2 type=truefalse skill=astro-components
? A `<style>` block inside an .astro component affects only that component by default.
= true
> Astro scopes component styles automatically (use `is:global` to opt out).
```

```exercise
astro-ex-render-card
```

> [!SUMMARY]
> - `.astro` = server frontmatter (`---`) + HTML template + scoped `<style>`.
> - Props via `Astro.props`, children via `<slot />`.
> - The output is static HTML with no JavaScript unless you opt in.
