---
id: rest-ex-pagination
title: Fetch every page
kind: write
difficulty: intermediate
runtime: node
lesson: rest-design
skills: rest-design
---
## Description
Write `async function fetchAll(path, pageSize)` that downloads **all** items of a paginated collection by requesting `?_limit=pageSize&_page=1`, `2`, … (append with `&` if the path already has a query string). Use the `X-Total-Count` response header to know when to stop. Return the items in order and print the number of requests made as `requests N`.

## Objective
Consume a paginated API correctly.

## Starter
```javascript
const api = process.env.PRACTICE_API;

async function fetchAll(path, pageSize) {
  const response = await fetch(`${api}${path}`);
  return response.json();
}
```

## Solution
```javascript
const api = process.env.PRACTICE_API;

async function fetchAll(path, pageSize) {
  const items = [];
  let page = 1, total = Infinity, requests = 0;
  const separator = path.includes("?") ? "&" : "?";
  while (items.length < total) {
    const response = await fetch(`${api}${path}${separator}_limit=${pageSize}&_page=${page}`);
    requests++;
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    total = Number(response.headers.get("x-total-count"));
    const batch = await response.json();
    if (batch.length === 0) break;
    items.push(...batch);
    page++;
  }
  console.log(`requests ${requests}`);
  return items;
}
```

## Explanation
The total from the header decides how many pages exist, so the loop stops exactly after the last one; an empty page is a safety net against an inconsistent total.

## Hints
1. Keep `page`, `items` and `total` (from `response.headers.get("x-total-count")`).
2. Loop while `items.length < total`.
3. Use `&` instead of `?` when the path already contains a query.

## Tests
```test name="All todos in pages of 4"
@@append
const todos = await fetchAll("/todos", 4);
console.log(todos.length, todos[0].id, todos.at(-1).id);
@@expect
requests 4
15 1 15
```
```test name="Filtered collection" hidden
@@append
const mine = await fetchAll("/todos?userId=2", 2);
console.log(mine.map(t => t.id).join(","));
@@expect
requests 2
2,7,12
```
