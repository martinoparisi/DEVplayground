---
id: astro-ex-render-card
title: Trasformare i componenti in HTML
---
## Description
In fase di build Astro trasforma i componenti in stringhe HTML. Scrivi `renderCard({ title, href, tags = [] }, children = "")` che restituisca:

```html
<article class="card"><h2><a href="/blog/hi">Hi &amp; welcome</a></h2><p>Body</p><ul><li>intro</li></ul></article>
```

- `title`, `href` e ogni tag vanno **sottoposti a escape HTML** (`&`, `<`, `>`, `"`, `'`);
- `children` è già HTML e viene inserito così com'è;
- l'`<ul>` compare solo quando ci sono tag.

Scrivi anche `renderPage(posts)` che restituisca `<main>` + le schede (figli `<p>{summary}</p>`, con escape) + `</main>`.

## Objective
Produrre HTML statico in sicurezza, come fa un passo di build.

## Explanation
Fare l'escape di ogni valore che arriva dai dati impedisce markup rotto e iniezione di script, cosa che i template di Astro fanno automaticamente per le `{espressioni}`. `children` è HTML fidato prodotto da altri componenti, quindi non viene sottoposto a escape.

## Hints
1. Scrivi un helper `escape` con una mappa di sostituzione per `& < > " '`.
2. Costruisci l'`<ul>` solo quando `tags.length > 0`.
3. `renderPage` trasforma i post in schede e le unisce.

## Test names
- Scheda
- Pagina
