## Content as data

Astro sites often live on Markdown: each post is a file with **frontmatter** (YAML metadata between `---` lines) and a body:

```markdown norun
---
title: Shipping an Astro site
date: 2026-03-14
tags: [astro, deploy]
draft: false
---
It took one evening to go from zero to a deployed blog…
```

**Content collections** declare where the files are and validate their frontmatter with a schema (built on Zod), so a missing title or a misspelled date fails the build instead of breaking a page:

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

Pages then query the collection with full type safety: `const posts = await getCollection("blog")`.

## What a loader does

Reading a collection means: list files, split frontmatter from body, parse and validate the data, and sort. Here is a small version of the parsing step:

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

Real frontmatter is full YAML (Astro uses a proper parser), but the shape of the result is the same: `{ data, body }`.

```quiz id=astro-content-q1 type=single skill=astro-content
? A post's frontmatter misses the required `title`. With a collection schema, what happens?
+ The build fails with a clear validation error
- The page renders with "undefined" as its title
- The post is silently skipped
> Schemas turn content mistakes into build errors.
```

```quiz id=astro-content-q2 type=multiple skill=astro-content
? Which belong in frontmatter rather than in the Markdown body?
+ The publication date
+ Tags
+ A draft flag
- The article's paragraphs
> Frontmatter is structured metadata; the body is the content.
```

```exercise
astro-ex-frontmatter
```

> [!SUMMARY]
> - Markdown files = frontmatter (YAML data) + body.
> - Content collections validate frontmatter with a schema and give typed queries.
> - Loaders list, parse, validate and sort entries — failures stop the build early.
