## Isole di interattività

La maggior parte di una pagina di contenuti è statica. Astro la genera come HTML e aggiunge JavaScript solo dove un componente ne ha bisogno. Un componente così è un'**isola**, idratata secondo una direttiva `client:`:

| Direttiva | Idrata |
|-----------|----------|
| `client:load` | subito al caricamento della pagina (UI interattiva visibile subito) |
| `client:idle` | quando il browser è inattivo |
| `client:visible` | quando il componente entra nella parte visibile della pagina |
| `client:media="(max-width: 50em)"` | quando una media query corrisponde |
| `client:only="react"` | viene mostrato solo nel browser (niente HTML dal server) |

```astro norun
---
import Header from "../components/Header.astro";       // static
import SearchBox from "../components/SearchBox.jsx";   // React
import Comments from "../components/Comments.svelte";  // Svelte
---
<Header />
<SearchBox client:load />
<article>…long static content…</article>
<Comments client:visible postId="42" />
```

Senza una direttiva, anche un componente React viene solo trasformato in HTML statico — niente JavaScript. Isole diverse possono perfino usare framework diversi.

## La stessa idea senza framework

Un'isola è solo «HTML generato sul server + un piccolo script che lo migliora». Qui la lista è HTML statico, e solo il pulsante «mi piace» diventa interattivo quando viene eseguito il suo script (premi **Anteprima**):

```html
<article>
  <h1>Islands explained</h1>
  <p>This paragraph is static HTML. No JavaScript is needed to read it.</p>
  <like-button data-count="12">♡ 12</like-button>
</article>
<script>
  // The island: a custom element that hydrates the server-rendered markup.
  customElements.define("like-button", class extends HTMLElement {
    connectedCallback() {
      let count = Number(this.dataset.count), liked = false;
      this.style.cursor = "pointer";
      this.addEventListener("click", () => {
        liked = !liked;
        this.textContent = `${liked ? "♥" : "♡"} ${count + (liked ? 1 : 0)}`;
      });
    }
  });
</script>
```

## Modalità di output e deploy

- **Statica** (predefinita): `astro build` scrive file HTML in `dist/` — ospitali ovunque (GitHub Pages, Netlify, un bucket S3, nginx).
- **Server** (`output: "server"` + un adapter per Node, Vercel, Netlify, Cloudflare…): le pagine vengono generate a ogni richiesta; le singole pagine possono comunque scegliere il prerendering.

```bash norun
npm create astro@latest my-site
cd my-site
npm run dev          # http://localhost:4321
npx astro add react  # add an integration (framework, Tailwind, sitemap…)
npm run build        # static files in dist/
```

```quiz id=astro-island-q1 type=single skill=astro-islands
? Un widget dei commenti sta in fondo a un lungo articolo. Quale direttiva evita di caricarne il JavaScript finché non serve?
+ `client:visible`
- `client:load`
- Nessuna direttiva: sarà comunque interattivo
- `client:only`
> client:visible idrata quando il widget entra nella parte visibile della pagina.
```

```quiz id=astro-island-q2 type=truefalse skill=astro-islands
? Un componente React usato in una pagina Astro senza alcuna direttiva client: diventa HTML statico senza JavaScript.
= true
> L'idratazione si attiva componente per componente.
```

```exercise
astro-ex-island
```

> [!SUMMARY]
> - Le isole sono componenti interattivi dentro pagine statiche; le direttive `client:*` scelgono quando idratarle.
> - Senza una direttiva, i componenti diventano solo HTML.
> - L'output statico si pubblica ovunque; l'output server richiede un adapter.
