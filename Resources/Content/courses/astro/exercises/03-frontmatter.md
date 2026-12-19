---
id: astro-ex-frontmatter
title: A tiny content collection
kind: write
difficulty: intermediate
runtime: node
lesson: astro-content
skills: astro-content
---
## Description
Write `loadCollection(files)` where `files` maps file names to Markdown sources. For each file:

1. split the frontmatter (between the first two `---` lines) from the body;
2. parse `key: value` lines: `[a, b]` → array of strings, `true`/`false` → booleans, everything else a string;
3. validate: `title` must be a non-empty string and `date` must match `YYYY-MM-DD`; otherwise collect the error `"<file>: invalid title"` or `"<file>: invalid date"` (title is checked first, one error per file);
4. default `tags` to `[]` and `draft` to `false`.

Return `{ entries, errors }` where `entries` are `{ id, data, body }` (id = file name without `.md`), sorted by date, newest first.

## Objective
Parse and validate structured content like a collection loader.

## Starter
```javascript
function loadCollection(files) {
  return { entries: Object.keys(files).map(id => ({ id })), errors: [] };
}
```

## Solution
```javascript
function parse(source) {
  const match = source.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!match) return { data: {}, body: source.trim() };
  const data = {};
  for (const line of match[1].split("\n")) {
    const found = line.match(/^(\w+):\s*(.*)$/);
    if (!found) continue;
    const raw = found[2].trim();
    data[found[1]] = raw.startsWith("[") && raw.endsWith("]")
      ? raw.slice(1, -1).split(",").map(s => s.trim()).filter(Boolean)
      : raw === "true" || raw === "false" ? raw === "true" : raw;
  }
  return { data, body: match[2].trim() };
}

function loadCollection(files) {
  const entries = [], errors = [];
  for (const [file, source] of Object.entries(files)) {
    const { data, body } = parse(source);
    if (typeof data.title !== "string" || !data.title) { errors.push(`${file}: invalid title`); continue; }
    if (!/^\d{4}-\d{2}-\d{2}$/.test(data.date ?? "")) { errors.push(`${file}: invalid date`); continue; }
    entries.push({ id: file.replace(/\.md$/, ""), data: { tags: [], draft: false, ...data }, body });
  }
  entries.sort((a, b) => b.data.date.localeCompare(a.data.date));
  return { entries, errors };
}
```

## Explanation
A regular expression separates the frontmatter block from the body. Each line becomes a typed value; defaults are merged *before* the parsed data so explicit values win. Invalid files are reported instead of crashing the whole collection.

## Hints
1. Match `/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/` to get the two parts.
2. Convert `[a, b]` lists and booleans; keep the rest as strings.
3. Validate, apply defaults with `{ tags: [], draft: false, ...data }`, then sort.

## Tests
```test name="Valid and invalid files"
@@append
const result = loadCollection({
  "first.md": "---\ntitle: First post\ndate: 2026-01-10\ntags: [intro, astro]\n---\nHello!",
  "second.md": "---\ntitle: Second\ndate: 2026-02-01\ndraft: true\n---\n\nMore.",
  "broken.md": "---\ntitle:\ndate: 2026-02-02\n---\nx",
  "nodate.md": "---\ntitle: No date\ndate: soon\n---\ny",
});
for (const e of result.entries) console.log(e.id, e.data.date, e.data.tags.join("+") || "-", e.data.draft, e.body);
console.log(result.errors.join(" | "));
@@expect
second 2026-02-01 - true More.
first 2026-01-10 intro+astro false Hello!
broken.md: invalid title | nodate.md: invalid date
```
