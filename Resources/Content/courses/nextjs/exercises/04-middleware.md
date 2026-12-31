---
id: next-ex-middleware
title: Locale and auth middleware
kind: write
difficulty: intermediate
runtime: node
lesson: next-deploy
skills: next-deploy
---
## Description
Write `middleware(request)` returning a `Response` redirect or `null` (continue):

1. Paths starting with `/admin` require a `session` cookie (the `cookie` header contains `session=`). Without it, redirect with status **307** to `/login?next=<original path>`.
2. Paths without a locale prefix (`/en` or `/it`) are redirected with status **308** to the same path prefixed with the preferred locale: `it` if the `accept-language` header starts with `it`, otherwise `en`. The query string is kept.
3. Static files (paths containing a `.`) and `/login` are never redirected.

Rule 3 is checked first, then rule 1, then rule 2.

## Objective
Inspect URLs and headers and build redirects with `URL`.

## Starter
```javascript
function middleware(request) {
  return null;
}
```

## Solution
```javascript
function middleware(request) {
  const url = new URL(request.url);
  const path = url.pathname;
  if (path.includes(".") || path === "/login") return null;

  if (path.startsWith("/admin")) {
    const hasSession = (request.headers.get("cookie") ?? "").includes("session=");
    if (!hasSession) {
      const login = new URL("/login", url);
      login.searchParams.set("next", path);
      return Response.redirect(login, 307);
    }
    return null;
  }

  if (!/^\/(en|it)(\/|$)/.test(path)) {
    const locale = (request.headers.get("accept-language") ?? "").toLowerCase().startsWith("it") ? "it" : "en";
    const target = new URL(`/${locale}${path === "/" ? "" : path}${url.search}`, url);
    return Response.redirect(target, 308);
  }
  return null;
}
```

## Explanation
`new URL(path, base)` builds absolute redirect targets and `searchParams.set` encodes the `next` value. The regular expression `^\/(en|it)(\/|$)` recognises a locale prefix without being fooled by paths like `/english`.

## Hints
1. Parse with `new URL(request.url)` and return early for files and `/login`.
2. For `/admin`, read `request.headers.get("cookie")`.
3. Build `new URL(\`/${locale}${path}${url.search}\`, url)` and `Response.redirect(target, 308)`.

## Tests
```test name="Redirect rules"
@@append
const run = (path, headers = {}) => {
  const r = middleware(new Request("https://site.example" + path, { headers }));
  return r ? `${r.status} ${r.headers.get("location")}` : "next";
};
console.log(run("/admin/users"));
console.log(run("/admin/users", { cookie: "theme=dark; session=1" }));
console.log(run("/pricing?plan=pro", { "accept-language": "it-IT,it;q=0.9" }));
console.log(run("/", { "accept-language": "de" }));
console.log(run("/en/pricing"));
console.log(run("/favicon.ico"));
console.log(run("/login"));
@@expect
307 https://site.example/login?next=%2Fadmin%2Fusers
next
308 https://site.example/it/pricing?plan=pro
308 https://site.example/en
next
next
next
```
