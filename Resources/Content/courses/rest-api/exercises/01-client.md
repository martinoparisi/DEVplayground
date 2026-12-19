---
id: rest-ex-client
title: A todo summary client
kind: write
difficulty: beginner
runtime: node
lesson: rest-http
skills: rest-http
---
## Description
Using `fetch` and `process.env.PRACTICE_API`, print a summary for users 1 to 3, one line each:

```text
Ada Lovelace: 3 todos, 1 done
```

Fetch the user from `/users/{id}` and their todos from `/users/{id}/todos`. Check `response.ok` and throw an `Error` with the status if a request fails.

## Objective
Make GET requests, check statuses and combine JSON responses.

## Starter
```javascript
const api = process.env.PRACTICE_API;
console.log("TODO");
```

## Solution
```javascript
const api = process.env.PRACTICE_API;

async function getJSON(path) {
  const response = await fetch(api + path);
  if (!response.ok) throw new Error(`GET ${path} failed with ${response.status}`);
  return response.json();
}

for (const id of [1, 2, 3]) {
  const [user, todos] = await Promise.all([getJSON(`/users/${id}`), getJSON(`/users/${id}/todos`)]);
  const done = todos.filter(t => t.completed).length;
  console.log(`${user.name}: ${todos.length} todos, ${done} done`);
}
```

## Explanation
A small helper centralises error handling. `Promise.all` fetches the user and their todos concurrently; the summary is computed from the JSON arrays.

## Hints
1. Write `getJSON(path)` that checks `response.ok`.
2. Fetch `/users/${id}` and `/users/${id}/todos`.
3. Count `completed` todos with `filter`.

## Tests
```test name="Summary"
@@expect
Ada Lovelace: 3 todos, 1 done
Alan Turing: 3 todos, 1 done
Grace Hopper: 3 todos, 1 done
```
