---
id: next-ex-middleware
title: Middleware per lingua e autenticazione
---
## Description
Scrivi `middleware(request)` che restituisca un reindirizzamento `Response` oppure `null` (prosegui):

1. I percorsi che iniziano con `/admin` richiedono un cookie `session` (l'header `cookie` contiene `session=`). Senza, reindirizza con stato **307** a `/login?next=<percorso originale>`.
2. I percorsi senza prefisso di lingua (`/en` o `/it`) vengono reindirizzati con stato **308** allo stesso percorso con il prefisso della lingua preferita: `it` se l'header `accept-language` inizia con `it`, altrimenti `en`. La query string viene mantenuta.
3. I file statici (percorsi che contengono un `.`) e `/login` non vengono mai reindirizzati.

Si controlla prima la regola 3, poi la 1, poi la 2.

## Objective
Esaminare URL e header e costruire reindirizzamenti con `URL`.

## Explanation
`new URL(path, base)` costruisce destinazioni di reindirizzamento assolute e `searchParams.set` codifica il valore di `next`. L'espressione regolare `^\/(en|it)(\/|$)` riconosce un prefisso di lingua senza farsi ingannare da percorsi come `/english`.

## Hints
1. Analizza con `new URL(request.url)` e restituisci subito per i file e per `/login`.
2. Per `/admin`, leggi `request.headers.get("cookie")`.
3. Costruisci `new URL(\`/${locale}${path}${url.search}\`, url)` e `Response.redirect(target, 308)`.

## Test names
- Regole di reindirizzamento
