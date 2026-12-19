---
id: rest-ex-auth
title: Authenticated requests with retry
kind: write
difficulty: intermediate
runtime: node
lesson: rest-auth
skills: rest-auth
---
## Description
Write `async function getSecure(tokens)` that tries each token in order against `GET /secure` (as `Authorization: Bearer <token>`). For each attempt print `try <token>: <status>`. Return the response JSON for the first token that gets a 200; if none works, throw an `Error("all tokens rejected")`. Never print a token longer than 4 characters in full: print its first 2 characters followed by `…`.

## Objective
Send bearer tokens, interpret 401 and avoid leaking secrets in logs.

## Starter
```javascript
const api = process.env.PRACTICE_API;

async function getSecure(tokens) {
  const response = await fetch(`${api}/secure`);
  return response.json();
}
```

## Solution
```javascript
const api = process.env.PRACTICE_API;

const mask = token => (token.length > 4 ? token.slice(0, 2) + "…" : token);

async function getSecure(tokens) {
  for (const token of tokens) {
    const response = await fetch(`${api}/secure`, { headers: { Authorization: `Bearer ${token}` } });
    console.log(`try ${mask(token)}: ${response.status}`);
    if (response.ok) return response.json();
  }
  throw new Error("all tokens rejected");
}
```

## Explanation
Each attempt sends the token in the standard header; a 401 means try the next one. Masking keeps credentials out of logs — a common source of leaks.

## Hints
1. `fetch(url, { headers: { Authorization: \`Bearer ${token}\` } })`.
2. Return on `response.ok`, otherwise continue.
3. Mask tokens longer than 4 characters.

## Tests
```test name="Second token works"
@@append
const data = await getSecure(["expired-token", "letmein"]);
console.log(data.user);
@@expect
try ex…: 401
try le…: 200
learner
```
```test name="All rejected"
@@append
try { await getSecure(["abc", "nope-nope"]); } catch (e) { console.log(e.message); }
@@expect
try abc: 401
try no…: 401
all tokens rejected
```
