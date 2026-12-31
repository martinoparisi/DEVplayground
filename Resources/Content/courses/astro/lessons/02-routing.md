## Files in src/pages are pages

Every `.astro` (or `.md`) file in `src/pages` becomes a route: `src/pages/about.astro` → `/about`, `src/pages/blog/index.astro` → `/blog`. Files can also be **endpoints** (`src/pages/feed.xml.js` returning an RSS response).

## Dynamic routes with getStaticPaths

A file with brackets in its name, like `src/pages/blog/[slug].astro`, is a template for many pages. In a static build Astro must know every page in advance, so the file exports `getStaticPaths()`, which returns one entry per page: `params` fill the URL, `props` are passed to the page.

```astro norun
---
// src/pages/blog/[slug].astro
import { getCollection } from "astro:content";

export async function getStaticPaths() {
  const posts = await getCollection("blog", ({ data }) => !data.draft);
  return posts.map(post => ({ params: { slug: post.id }, props: { post } }));
}

const { post } = Astro.props;
---
<h1>{post.data.title}</h1>
```

The logic is ordinary JavaScript. Here it is with an in-memory list of posts — including tag pages, a common pattern:

```js
const posts = [
  { slug: "hello-astro", title: "Hello Astro", tags: ["astro", "intro"], draft: false },
  { slug: "islands", title: "Islands explained", tags: ["astro", "performance"], draft: false },
  { slug: "wip", title: "Work in progress", tags: ["astro"], draft: true },
];

function getStaticPaths() {
  const published = posts.filter(p => !p.draft);
  const postPages = published.map(post => ({ params: { slug: post.slug }, props: { post } }));
  const tags = [...new Set(published.flatMap(p => p.tags))].sort();
  const tagPages = tags.map(tag => ({ params: { slug: `tags/${tag}` }, props: { posts: published.filter(p => p.tags.includes(tag)) } }));
  return [...postPages, ...tagPages];
}

for (const page of getStaticPaths()) {
  const count = page.props.posts ? `${page.props.posts.length} posts` : page.props.post.title;
  console.log(`/blog/${page.params.slug} → ${count}`);
}
```

The draft never becomes a page, and each tag gets its own listing. (A rest parameter file `[...slug].astro` can produce multi-segment URLs like `tags/astro`.)

## Pagination

For long lists, Astro passes a `paginate()` helper to `getStaticPaths`: `return paginate(posts, { pageSize: 10 })` generates `/blog/1`, `/blog/2`, … with a `page` prop containing `data`, `currentPage`, `lastPage` and `url.prev`/`url.next`. You'll implement the same thing in the exercise.

```quiz id=astro-route-q1 type=single skill=astro-routing
? In a static build, why does `[slug].astro` need getStaticPaths?
+ Astro must know every slug at build time to generate one HTML file per page
- To fetch data in the browser
- To enable client-side routing
> Static output means every page is produced ahead of time.
```

```quiz id=astro-route-q2 type=single skill=astro-routing
? Which file serves `/projects` ?
+ `src/pages/projects.astro` or `src/pages/projects/index.astro`
- `src/components/projects.astro`
- `src/projects/page.astro`
> Only files under src/pages become routes.
```

```exercise
astro-ex-static-paths
```

> [!SUMMARY]
> - `src/pages` files become routes; brackets create dynamic routes.
> - `getStaticPaths()` returns `{ params, props }` for every page of a dynamic route.
> - `paginate()` splits long lists into numbered pages with prev/next links.
