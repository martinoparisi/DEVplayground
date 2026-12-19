---
id: astro-ex-render-card
title: Render components to HTML
kind: write
difficulty: beginner
runtime: node
lesson: astro-components
skills: astro-components
---
## Description
At build time Astro turns components into HTML strings. Write `renderCard({ title, href, tags = [] }, children = "")` returning:

```html
<article class="card"><h2><a href="/blog/hi">Hi &amp; welcome</a></h2><p>Body</p><ul><li>intro</li></ul></article>
```

- `title`, `href` and every tag must be **HTML-escaped** (`&`, `<`, `>`, `"`, `'`);
- `children` is already HTML and is inserted as is;
- the `<ul>` appears only when there are tags.

Also write `renderPage(posts)` that returns `<main>` + the cards (children `<p>{summary}</p>`, escaped) + `</main>`.

## Objective
Produce static HTML safely, the way a build step does.

## Starter
```javascript
function renderCard({ title, href, tags = [] }, children = "") {
  return `<article class="card"><h2><a href="${href}">${title}</a></h2>${children}</article>`;
}

function renderPage(posts) {
  return "<main></main>";
}
```

## Solution
```javascript
const escape = value => String(value).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

function renderCard({ title, href, tags = [] }, children = "") {
  const list = tags.length ? `<ul>${tags.map(t => `<li>${escape(t)}</li>`).join("")}</ul>` : "";
  return `<article class="card"><h2><a href="${escape(href)}">${escape(title)}</a></h2>${children}${list}</article>`;
}

function renderPage(posts) {
  return `<main>${posts.map(p => renderCard(p, `<p>${escape(p.summary)}</p>`)).join("")}</main>`;
}
```

## Explanation
Escaping every value that comes from data prevents broken markup and script injection, which Astro's templates do automatically for `{expressions}`. `children` is trusted HTML produced by other components, so it isn't escaped.

## Hints
1. Write an `escape` helper with a replacement map for `& < > " '`.
2. Build the `<ul>` only when `tags.length > 0`.
3. `renderPage` maps posts to cards and joins them.

## Tests
```test name="Card"
@@append
console.log(renderCard({ title: "Hi & welcome", href: "/blog/hi", tags: ["intro"] }, "<p>Body</p>"));
console.log(renderCard({ title: "<script>", href: '/x"y' }));
@@expect
<article class="card"><h2><a href="/blog/hi">Hi &amp; welcome</a></h2><p>Body</p><ul><li>intro</li></ul></article>
<article class="card"><h2><a href="/x&quot;y">&lt;script&gt;</a></h2></article>
```
```test name="Page" hidden
@@append
console.log(renderPage([{ title: "A", href: "/a", summary: "1 < 2" }, { title: "B", href: "/b", tags: ["x"], summary: "ok" }]));
@@expect
<main><article class="card"><h2><a href="/a">A</a></h2><p>1 &lt; 2</p></article><article class="card"><h2><a href="/b">B</a></h2><p>ok</p><ul><li>x</li></ul></article></main>
```
