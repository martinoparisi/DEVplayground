---
id: astro-ex-static-paths
title: getStaticPaths with pagination
kind: write
difficulty: intermediate
runtime: node
lesson: astro-routing
skills: astro-routing
---
## Description
Implement `paginate(items, { pageSize, base })` like Astro's helper. It returns one entry per page:

```js
{ params: { page: "2" }, props: { page: { data, currentPage: 2, lastPage: 3, total: 7, url: { prev: "/blog/1", next: "/blog/3" } } } }
```

- pages are numbered from 1; `params.page` is a string;
- `url.prev` is `null` on the first page and `url.next` is `null` on the last;
- an empty list still produces one (empty) page.

Then write `getStaticPaths(posts)` that keeps only non-draft posts, sorts them by `date` (newest first), and paginates them with `pageSize: 2` and `base: "/blog"`.

## Objective
Generate the list of pages a static build must produce.

## Starter
```javascript
function paginate(items, { pageSize, base }) {
  return [{ params: { page: "1" }, props: { page: { data: items } } }];
}

function getStaticPaths(posts) {
  return paginate(posts, { pageSize: 2, base: "/blog" });
}
```

## Solution
```javascript
function paginate(items, { pageSize, base }) {
  const lastPage = Math.max(1, Math.ceil(items.length / pageSize));
  return Array.from({ length: lastPage }, (_, index) => {
    const currentPage = index + 1;
    return {
      params: { page: String(currentPage) },
      props: {
        page: {
          data: items.slice(index * pageSize, currentPage * pageSize),
          currentPage,
          lastPage,
          total: items.length,
          url: {
            prev: currentPage > 1 ? `${base}/${currentPage - 1}` : null,
            next: currentPage < lastPage ? `${base}/${currentPage + 1}` : null,
          },
        },
      },
    };
  });
}

function getStaticPaths(posts) {
  const published = posts.filter(p => !p.draft).sort((a, b) => b.date.localeCompare(a.date));
  return paginate(published, { pageSize: 2, base: "/blog" });
}
```

## Explanation
`Math.ceil(length / pageSize)` gives the number of pages (at least 1). Each page slices its items and computes neighbour URLs, which templates use for "previous/next" links.

## Hints
1. `lastPage = Math.max(1, Math.ceil(items.length / pageSize))`.
2. Use `Array.from({ length: lastPage }, (_, i) => …)` and `slice`.
3. Filter drafts and sort by date string descending before paginating.

## Tests
```test name="Blog pages"
@@append
const posts = [
  { slug: "a", date: "2026-01-05", draft: false }, { slug: "b", date: "2026-03-01", draft: false },
  { slug: "c", date: "2026-02-10", draft: true }, { slug: "d", date: "2026-02-20", draft: false },
  { slug: "e", date: "2025-12-24", draft: false },
];
for (const { params, props: { page } } of getStaticPaths(posts)) {
  console.log(params.page, page.data.map(p => p.slug).join(","), page.currentPage + "/" + page.lastPage, page.total, page.url.prev, page.url.next);
}
@@expect
1 b,d 1/2 4 null /blog/2
2 a,e 2/2 4 /blog/1 null
```
```test name="Empty list" hidden
@@append
console.log(JSON.stringify(paginate([], { pageSize: 5, base: "/x" })));
@@expect
[{"params":{"page":"1"},"props":{"page":{"data":[],"currentPage":1,"lastPage":1,"total":0,"url":{"prev":null,"next":null}}}}]
```
