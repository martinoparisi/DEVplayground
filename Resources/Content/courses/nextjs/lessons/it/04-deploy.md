## Middleware

`middleware.ts` nella radice del progetto viene eseguito **prima** che una richiesta raggiunga una route. Si usa per reindirizzamenti, controlli di autenticazione, riscritture e header. Riceve la richiesta e restituisce una risposta (oppure lascia proseguire la richiesta):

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

In un progetto reale lo esporti e scegli i percorsi su cui viene eseguito:

```ts norun
import { NextResponse, type NextRequest } from "next/server";

export function middleware(request: NextRequest) {
  if (!request.cookies.has("session")) return NextResponse.redirect(new URL("/login", request.url));
}

export const config = { matcher: ["/dashboard/:path*"] };
```

## Da zero alla produzione

Creare ed eseguire un progetto richiede Node.js e npm nel tuo terminale (la sandbox non ha accesso a internet):

```bash norun
npx create-next-app@latest my-app      # TypeScript, ESLint, Tailwind, App Router: accept the defaults
cd my-app
npm run dev                              # development server with hot reload on http://localhost:3000
npm run build                            # production build: reports which routes are static (○) or dynamic (ƒ)
npm start                                # serve the production build
```

`next build` stampa una tabella delle route: `○` statica, `●` generata staticamente con parametri (SSG), `ƒ` dinamica. Leggerla ti dice se le tue scelte di cache hanno funzionato.

## Opzioni di deploy

| Destinazione | Come |
|--------|-----|
| Vercel / Netlify | collega il repository Git; ogni push fa un deploy, i branch ricevono URL di anteprima |
| Il tuo server o VPS | `npm run build && npm start` dietro un reverse proxy, oppure la build `output: "standalone"` in un'immagine Docker |
| Hosting statico | `output: "export"` produce HTML/CSS/JS semplici (senza funzioni lato server come il rendering dinamico o i Route Handler) |

Le variabili d'ambiente stanno in `.env.local` (mai versionato). Solo le variabili con il prefisso `NEXT_PUBLIC_` vengono esposte al browser; tutto il resto resta sul server.

```quiz id=next-deploy-q1 type=single skill=next-deploy
? Quale variabile d'ambiente si può leggere in un Client Component?
+ `NEXT_PUBLIC_MAP_KEY`
- `DATABASE_URL`
- `SECRET_KEY`
- Tutte
> Solo il prefisso NEXT_PUBLIC_ viene incorporato nei bundle del client; i segreti restano lato server.
```

```quiz id=next-deploy-q2 type=single skill=next-deploy
? Nell'output di `next build` una route è marcata `ƒ`. Che cosa significa?
+ Viene mostrata dinamicamente a ogni richiesta
- La sua build è fallita
- È un file HTML statico
- È solo un Route Handler
> ○ è statica, ● pre-generata con parametri, ƒ dinamica.
```

```exercise
next-ex-middleware
```

> [!SUMMARY]
> - Il middleware viene eseguito prima delle route: reindirizzamenti, controlli di autenticazione, riscritture; limitalo con `matcher`.
> - `create-next-app`, `npm run dev`, `npm run build` (controlla ○/●/ƒ), `npm start`.
> - Fai il deploy su una piattaforma, sul tuo server (standalone/Docker) o come export statico; solo le variabili `NEXT_PUBLIC_` arrivano al browser.
