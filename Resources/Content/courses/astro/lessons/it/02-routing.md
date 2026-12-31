## I file in src/pages sono pagine

Ogni file `.astro` (o `.md`) in `src/pages` diventa una route: `src/pages/about.astro` → `/about`, `src/pages/blog/index.astro` → `/blog`. I file possono essere anche **endpoint** (`src/pages/feed.xml.js` che restituisce una risposta RSS).

## Route dinamiche con getStaticPaths

Un file con le parentesi quadre nel nome, come `src/pages/blog/[slug].astro`, è un modello per molte pagine. In una build statica Astro deve conoscere ogni pagina in anticipo, quindi il file esporta `getStaticPaths()`, che restituisce una voce per pagina: i `params` riempiono l'URL, le `props` vengono passate alla pagina.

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

La logica è normale JavaScript. Eccola con un elenco di post in memoria — comprese le pagine dei tag, uno schema comune:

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

La bozza non diventa mai una pagina, e ogni tag riceve il proprio elenco. (Un file con parametro rest `[...slug].astro` può produrre URL con più segmenti come `tags/astro`.)

## Paginazione

Per gli elenchi lunghi, Astro passa a `getStaticPaths` un helper `paginate()`: `return paginate(posts, { pageSize: 10 })` genera `/blog/1`, `/blog/2`, … con una prop `page` che contiene `data`, `currentPage`, `lastPage` e `url.prev`/`url.next`. Nell'esercizio implementerai la stessa cosa.

```quiz id=astro-route-q1 type=single skill=astro-routing
? In una build statica, perché `[slug].astro` ha bisogno di getStaticPaths?
+ Astro deve conoscere ogni slug in fase di build per generare un file HTML per pagina
- Per scaricare dati nel browser
- Per attivare il routing lato client
> Un output statico significa che ogni pagina viene prodotta in anticipo.
```

```quiz id=astro-route-q2 type=single skill=astro-routing
? Quale file serve `/projects`?
+ `src/pages/projects.astro` oppure `src/pages/projects/index.astro`
- `src/components/projects.astro`
- `src/projects/page.astro`
> Solo i file sotto src/pages diventano route.
```

```exercise
astro-ex-static-paths
```

> [!SUMMARY]
> - I file di `src/pages` diventano route; le parentesi quadre creano route dinamiche.
> - `getStaticPaths()` restituisce `{ params, props }` per ogni pagina di una route dinamica.
> - `paginate()` divide gli elenchi lunghi in pagine numerate con link precedente/successivo.
