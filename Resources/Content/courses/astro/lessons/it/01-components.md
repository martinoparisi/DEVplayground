## Prima l'HTML

Astro costruisce siti veloci e incentrati sui contenuti — blog, documentazione, pagine di marketing, portfolio. La sua idea chiave: generare tutto come **HTML semplice in fase di build**, e inviare JavaScript solo per i pochi componenti che hanno davvero bisogno di interattività (le «isole», lezione 4).

Un componente `.astro` ha due parti: uno script di **frontmatter** tra delimitatori `---` (viene eseguito sul server, in fase di build) e un **template** simile all'HTML:

```astro norun
---
// src/components/Card.astro
interface Props {
  title: string;
  href: string;
  tags?: string[];
}
const { title, href, tags = [] } = Astro.props;
const slug = title.toLowerCase().replaceAll(" ", "-");
---
<article class="card" id={slug}>
  <h2><a href={href}>{title}</a></h2>
  <slot />                                  <!-- children go here -->
  {tags.length > 0 && <ul>{tags.map(tag => <li>{tag}</li>)}</ul>}
</article>

<style>
  /* scoped: only affects this component */
  .card { border: 1px solid #ddd; border-radius: 12px; padding: 1rem; }
</style>
```

Usarlo da una pagina somiglia al JSX:

```astro norun
---
import Card from "../components/Card.astro";
const posts = [{ title: "Hello Astro", href: "/blog/hello", tags: ["intro"] }];
---
<main>
  {posts.map(post => <Card {...post}><p>A first post.</p></Card>)}
</main>
```

## Che cosa arriva al browser

La build trasforma quei componenti in HTML statico con CSS circoscritto — nessun runtime di framework. Questo è più o meno ciò che scarica il visitatore (premi **Anteprima**):

```html
<style>
  .card[data-astro-cid-x7] { border: 1px solid #ddd; border-radius: 12px; padding: 1rem; font-family: system-ui; margin: 1rem; }
</style>
<main>
  <article class="card" id="hello-astro" data-astro-cid-x7>
    <h2><a href="/blog/hello">Hello Astro</a></h2>
    <p>A first post.</p>
    <ul><li>intro</li></ul>
  </article>
</main>
```

Gli attributi `data-astro-cid` sono il modo in cui Astro limita uno `<style>` a un solo componente. Poiché non c'è JavaScript da scaricare, analizzare ed eseguire, pagine come questa si caricano e si mostrano molto in fretta.

## Differenze rispetto al JSX

- `class` (non `className`) e normali attributi HTML.
- Il codice del frontmatter viene eseguito **una volta sul server**: niente stato, niente gestori di eventi nei file `.astro`.
- `<slot />` (e gli slot con nome `<slot name="footer" />`) invece di `children`.
- Puoi usare componenti React, Vue, Svelte… dentro le pagine Astro quando ti serve interattività.

```quiz id=astro-comp-q1 type=single skill=astro-components
? Dove viene eseguito il codice tra i delimitatori `---` di un file .astro?
+ Sul server, quando la pagina viene generata (o mostrata su richiesta)
- Nel browser dopo il caricamento della pagina
- In un web worker
> Il frontmatter è solo lato server; il suo output è HTML.
```

```quiz id=astro-comp-q2 type=truefalse skill=astro-components
? Un blocco `<style>` dentro un componente .astro per default riguarda solo quel componente.
= true
> Astro circoscrive automaticamente gli stili dei componenti (usa `is:global` per evitarlo).
```

```exercise
astro-ex-render-card
```

> [!SUMMARY]
> - `.astro` = frontmatter lato server (`---`) + template HTML + `<style>` circoscritto.
> - Props tramite `Astro.props`, figli tramite `<slot />`.
> - L'output è HTML statico senza JavaScript, a meno che tu non lo richieda.
