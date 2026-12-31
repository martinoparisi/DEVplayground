## Middleware

`middleware.ts` at the project root runs **before** a request reaches a route. It's used for redirects, authentication checks, rewrites and headers. It receives the request and returns a response (or lets the request continue):

```js
// Simplified middleware logic using Web-standard objects (Next.js wraps them in NextRequest/NextResponse).
function middleware(request) {
  const url = new URL(request.url);
  const session = request.headers.get("cookie")?.includes("session=") ?? false;

  if (url.pathname.startsWith("/dashboard") && !session) {
    const login = new URL("/login", url);
    login.searchParams.set("next", url.pathname);
    return Response.redirect(login, 307);
  }
  if (url.pathname === "/old-blog") return Response.redirect(new URL("/blog", url), 308);
  return null;                                   // continue to the route
}

for (const [path, cookie] of [["/dashboard/stats", ""], ["/dashboard/stats", "session=abc"], ["/old-blog", ""], ["/about", ""]]) {
  const response = middleware(new Request(`https://shop.example${path}`, { headers: { cookie } }));
  console.log(path, cookie ? "(logged in)" : "", "→", response ? `${response.status} ${response.headers.get("location")}` : "continue");
}
```

In a real project you export it and choose the paths it runs on:

```ts norun
import { NextResponse, type NextRequest } from "next/server";

export function middleware(request: NextRequest) {
  if (!request.cookies.has("session")) return NextResponse.redirect(new URL("/login", request.url));
}

export const config = { matcher: ["/dashboard/:path*"] };
```

## From zero to production

Creating and running a project needs Node.js and npm in your own terminal (the sandbox has no internet access):

```bash norun
npx create-next-app@latest my-app      # TypeScript, ESLint, Tailwind, App Router: accept the defaults
cd my-app
npm run dev                              # development server with hot reload on http://localhost:3000
npm run build                            # production build: reports which routes are static (○) or dynamic (ƒ)
npm start                                # serve the production build
```

`next build` prints a table of routes: `○` static, `●` statically generated with params (SSG), `ƒ` dynamic. Reading it tells you whether your caching choices worked.

## Deployment options

| Target | How |
|--------|-----|
| Vercel / Netlify | connect the Git repository; every push deploys, branches get preview URLs |
| Your own server or VPS | `npm run build && npm start` behind a reverse proxy, or the `output: "standalone"` build in a Docker image |
| Static hosting | `output: "export"` produces plain HTML/CSS/JS (no server features such as dynamic rendering or Route Handlers) |

Environment variables live in `.env.local` (never committed). Only variables prefixed with `NEXT_PUBLIC_` are exposed to the browser; everything else stays on the server.

```quiz id=next-deploy-q1 type=single skill=next-deploy
? Which environment variable is readable in a Client Component?
+ `NEXT_PUBLIC_MAP_KEY`
- `DATABASE_URL`
- `SECRET_KEY`
- All of them
> Only the NEXT_PUBLIC_ prefix is inlined into client bundles; secrets stay server-side.
```

```quiz id=next-deploy-q2 type=single skill=next-deploy
? In the `next build` output a route is marked `ƒ`. What does that mean?
+ It is rendered dynamically on each request
- It failed to build
- It is a static HTML file
- It is a Route Handler only
> ○ is static, ● pre-rendered with params, ƒ dynamic.
```

```exercise
next-ex-middleware
```

> [!SUMMARY]
> - Middleware runs before routes: redirects, auth checks, rewrites; scope it with `matcher`.
> - `create-next-app`, `npm run dev`, `npm run build` (check ○/●/ƒ), `npm start`.
> - Deploy to a platform, your own server (standalone/Docker) or as a static export; only `NEXT_PUBLIC_` env vars reach the browser.
