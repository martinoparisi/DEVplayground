## Islands of interactivity

Most of a content page is static. Astro renders it to HTML and adds JavaScript only where a component needs it. Such a component is an **island**, hydrated according to a `client:` directive:

| Directive | Hydrates |
|-----------|----------|
| `client:load` | immediately on page load (above-the-fold interactive UI) |
| `client:idle` | when the browser is idle |
| `client:visible` | when the component scrolls into view |
| `client:media="(max-width: 50em)"` | when a media query matches |
| `client:only="react"` | renders only in the browser (no server HTML) |

```astro norun
---
import Header from "../components/Header.astro";       // static
import SearchBox from "../components/SearchBox.jsx";   // React
import Comments from "../components/Comments.svelte";  // Svelte
---
<Header />
<SearchBox client:load />
<article>…long static content…</article>
<Comments client:visible postId="42" />
```

Without a directive, even a React component is rendered to static HTML only — no JavaScript. Different islands can even use different frameworks.

## The same idea without a framework

An island is just "server-rendered HTML + a small script that enhances it". Here the list is static HTML, and only the like button becomes interactive when its script runs (press **Preview**):

```html
<article>
  <h1>Islands explained</h1>
  <p>This paragraph is static HTML. No JavaScript is needed to read it.</p>
  <like-button data-count="12">♡ 12</like-button>
</article>
<script>
  // The island: a custom element that hydrates the server-rendered markup.
  customElements.define("like-button", class extends HTMLElement {
    connectedCallback() {
      let count = Number(this.dataset.count), liked = false;
      this.style.cursor = "pointer";
      this.addEventListener("click", () => {
        liked = !liked;
        this.textContent = `${liked ? "♥" : "♡"} ${count + (liked ? 1 : 0)}`;
      });
    }
  });
</script>
```

## Output modes and deployment

- **Static** (default): `astro build` writes HTML files to `dist/` — host them anywhere (GitHub Pages, Netlify, an S3 bucket, nginx).
- **Server** (`output: "server"` + an adapter for Node, Vercel, Netlify, Cloudflare…): pages are rendered on request; individual pages can still opt into prerendering.

```bash norun
npm create astro@latest my-site
cd my-site
npm run dev          # http://localhost:4321
npx astro add react  # add an integration (framework, Tailwind, sitemap…)
npm run build        # static files in dist/
```

```quiz id=astro-island-q1 type=single skill=astro-islands
? A comments widget sits at the bottom of a long article. Which directive avoids loading its JavaScript until needed?
+ `client:visible`
- `client:load`
- No directive: it will still be interactive
- `client:only`
> client:visible hydrates when the widget scrolls into view.
```

```quiz id=astro-island-q2 type=truefalse skill=astro-islands
? A React component used in an Astro page without any client: directive becomes static HTML with no JavaScript.
= true
> Hydration is opt-in per component.
```

```exercise
astro-ex-island
```

> [!SUMMARY]
> - Islands are interactive components inside static pages; `client:*` directives choose when they hydrate.
> - Without a directive, components render to HTML only.
> - Static output deploys anywhere; server output needs an adapter.
