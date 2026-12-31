---
id: next-ex-match-route
title: Match a URL to a route
kind: write
difficulty: intermediate
runtime: node
lesson: next-routing
skills: next-routing
---
## Description
Implement the matching rules of the App Router. `matchRoute(routes, pathname)` receives route patterns written like folder paths (`"/"`, `"/about"`, `"/blog/[slug]"`, `"/shop/[...path]"`) and a URL path. Return `{ route, params }` for the best match, or `null`:

- static segments must match exactly; `[name]` matches one segment; `[...name]` matches one or more remaining segments (as an array);
- when several routes match, prefer the one with more **static** segments, then the one without a catch-all;
- trailing slashes are ignored.

## Objective
Translate file-system routing conventions into code.

## Starter
```javascript
function matchRoute(routes, pathname) {
  return routes.includes(pathname) ? { route: pathname, params: {} } : null;
}
```

## Solution
```javascript
function matchRoute(routes, pathname) {
  const parts = pathname.split("/").filter(Boolean);
  let best = null;
  for (const route of routes) {
    const pattern = route.split("/").filter(Boolean);
    const params = {};
    let ok = true, staticCount = 0, catchAll = false;
    for (let i = 0; i < pattern.length && ok; i++) {
      const segment = pattern[i];
      const rest = segment.match(/^\[\.\.\.(\w+)\]$/);
      const dynamic = segment.match(/^\[(\w+)\]$/);
      if (rest) {
        if (i !== pattern.length - 1 || parts.length <= i) ok = false;
        else { params[rest[1]] = parts.slice(i); catchAll = true; }
      } else if (dynamic) {
        if (parts[i] === undefined) ok = false; else params[dynamic[1]] = parts[i];
      } else if (parts[i] === segment) {
        staticCount++;
      } else {
        ok = false;
      }
    }
    if (ok && !catchAll && pattern.length !== parts.length) ok = false;
    if (!ok) continue;
    const score = staticCount * 2 + (catchAll ? 0 : 1);
    if (!best || score > best.score) best = { route, params, score };
  }
  return best && { route: best.route, params: best.params };
}
```

## Explanation
Each pattern is compared segment by segment. A catch-all must be the last segment and absorbs everything left; otherwise the number of segments must be equal. A score that counts static segments first, then penalises catch-alls, reproduces Next.js' "most specific route wins" rule.

## Hints
1. Split both strings on `/` and drop empty parts (this also ignores trailing slashes).
2. Recognise `[x]` and `[...x]` with regular expressions; collect params as you go.
3. Keep the candidate with the best score: static segments × 2, +1 if not a catch-all.

## Tests
```test name="Static and dynamic routes"
@@append
const routes = ["/", "/about", "/blog", "/blog/[slug]", "/blog/new", "/shop/[...path]"];
for (const p of ["/", "/about/", "/blog/hello-world", "/blog/new", "/shop/a/b", "/shop", "/contact"]) {
  console.log(p, JSON.stringify(matchRoute(routes, p)));
}
@@expect
/ {"route":"/","params":{}}
/about/ {"route":"/about","params":{}}
/blog/hello-world {"route":"/blog/[slug]","params":{"slug":"hello-world"}}
/blog/new {"route":"/blog/new","params":{}}
/shop/a/b {"route":"/shop/[...path]","params":{"path":["a","b"]}}
/shop null
/contact null
```
```test name="Specificity" hidden
@@append
const routes = ["/[lang]/[...rest]", "/[lang]/docs/[page]", "/en/docs/[page]"];
console.log(JSON.stringify(matchRoute(routes, "/en/docs/intro")));
console.log(JSON.stringify(matchRoute(routes, "/it/docs/intro")));
console.log(JSON.stringify(matchRoute(routes, "/it/blog/x/y")));
@@expect
{"route":"/en/docs/[page]","params":{"page":"intro"}}
{"route":"/[lang]/docs/[page]","params":{"lang":"it","page":"intro"}}
{"route":"/[lang]/[...rest]","params":{"lang":"it","rest":["blog","x","y"]}}
```
