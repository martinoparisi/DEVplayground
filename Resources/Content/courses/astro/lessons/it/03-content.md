## I contenuti come dati

I siti Astro spesso vivono di Markdown: ogni post è un file con un **frontmatter** (metadati YAML tra righe `---`) e un corpo:

```markdown norun
---
title: Shipping an Astro site
date: 2026-03-14
tags: [astro, deploy]
draft: false
---
It took one evening to go from zero to a deployed blog…
```

Le **content collection** dichiarano dove stanno i file e ne validano il frontmatter con uno schema (basato su Zod), così un titolo mancante o una data scritta male fanno fallire la build invece di rompere una pagina:

```ts norun
// src/content.config.ts
import { defineCollection, z } from "astro:content";
import { glob } from "astro/loaders";

const blog = defineCollection({
  loader: glob({ pattern: "**/*.md", base: "./src/content/blog" }),
  schema: z.object({
    title: z.string(),
    date: z.coerce.date(),
    tags: z.array(z.string()).default([]),
    draft: z.boolean().default(false),
  }),
});

export const collections = { blog };
```

Le pagine interrogano poi la collection con piena sicurezza dei tipi: `const posts = await getCollection("blog")`.

## Che cosa fa un loader

Leggere una collection significa: elencare i file, separare il frontmatter dal corpo, analizzare e validare i dati, e ordinare. Ecco una piccola versione del passo di analisi:

```js
function parseFrontmatter(source) {
  const match = source.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!match) return { data: {}, body: source };
  const data = {};
  for (const line of match[1].split("\n")) {
    const [, key, raw] = line.match(/^(\w+):\s*(.*)$/) ?? [];
    if (!key) continue;
    data[key] = raw.startsWith("[") ? raw.slice(1, -1).split(",").map(s => s.trim()).filter(Boolean)
      : raw === "true" || raw === "false" ? raw === "true"
      : raw;
  }
  return { data, body: match[2].trim() };
}

const file = "---\ntitle: Shipping an Astro site\ndate: 2026-03-14\ntags: [astro, deploy]\ndraft: false\n---\nIt took one evening.";
const { data, body } = parseFrontmatter(file);
console.log(data.title, "|", data.tags.join("+"), "|", data.draft, "|", body);
```

Il frontmatter reale è YAML completo (Astro usa un parser vero), ma la forma del risultato è la stessa: `{ data, body }`.

```quiz id=astro-content-q1 type=single skill=astro-content
? Il frontmatter di un post non ha il `title` obbligatorio. Con uno schema della collection, che cosa succede?
+ La build fallisce con un errore di validazione chiaro
- La pagina viene mostrata con «undefined» come titolo
- Il post viene saltato in silenzio
> Gli schemi trasformano gli errori nei contenuti in errori di build.
```

```quiz id=astro-content-q2 type=multiple skill=astro-content
? Che cosa va nel frontmatter invece che nel corpo Markdown?
+ La data di pubblicazione
+ I tag
+ Un flag di bozza
- I paragrafi dell'articolo
> Il frontmatter sono metadati strutturati; il corpo è il contenuto.
```

```exercise
astro-ex-frontmatter
```

> [!SUMMARY]
> - File Markdown = frontmatter (dati YAML) + corpo.
> - Le content collection validano il frontmatter con uno schema e danno query tipizzate.
> - I loader elencano, analizzano, validano e ordinano le voci — i fallimenti fermano subito la build.
