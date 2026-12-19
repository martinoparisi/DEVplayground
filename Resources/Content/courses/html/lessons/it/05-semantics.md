## HTML semantico

Una pagina fatta solo di `<div>` può sembrare giusta, ma non dice nulla su *che cosa* sia ogni parte. Gli elementi semantici descrivono il loro ruolo:

```html
<header>
  <a href="/">Dev Blog</a>
  <nav aria-label="Main">
    <ul>
      <li><a href="/articles">Articles</a></li>
      <li><a href="/about">About</a></li>
    </ul>
  </nav>
</header>
<main>
  <article>
    <h1>Why semantics matter</h1>
    <p>Published <time datetime="2026-11-22">22 November 2026</time></p>
    <section>
      <h2>Screen readers</h2>
      <p>Landmarks let users jump straight to the content.</p>
    </section>
  </article>
  <aside>
    <h2>Related</h2>
    <p>Accessibility basics.</p>
  </aside>
</main>
<footer>© 2026 Dev Blog</footer>
```

| Elemento | Significato |
|---------|---------|
| `<header>` | Contenuto introduttivo o intestazione del sito |
| `<nav>` | Un blocco importante di link di navigazione |
| `<main>` | Il contenuto principale — esattamente uno per pagina |
| `<article>` | Contenuto autonomo (post, scheda, commento) |
| `<section>` | Un gruppo tematico, di solito con un titolo |
| `<aside>` | Contenuto collaterale (barra laterale, link correlati) |
| `<footer>` | Piè di pagina della pagina o di una sezione |

Usa `<div>` (e `<span>` per il testo in linea) solo quando nessun elemento semantico è adatto — di solito come aggancio per lo stile.

## Perché conta

- **Accessibilità**: i lettori di schermo elencano le aree della pagina (`main`, `nav`…) e i titoli, così gli utenti possono saltare invece di ascoltare tutto.
- **Supporto da tastiera**: i veri `<button>` ricevono il focus e rispondono a Invio/Spazio; un `<div>` cliccabile non fa nessuna delle due cose senza lavoro in più.
- **SEO**: i motori di ricerca capiscono quale parte è l'articolo principale.
- **Manutenibilità**: `<nav>` si spiega da solo; `<div class="x7">` no.

```quiz id=html-sem-q1 type=single skill=html-semantics
? Un controllo cliccabile «Salva» dovrebbe essere…
+ Un `<button>`
- Un `<div>` con un gestore di clic
- Uno `<span>` con lo stile di un pulsante
- Un `<a>` senza `href`
> I pulsanti ricevono il focus, si usano da tastiera e vengono annunciati come pulsanti — gratis.
```

## Basi di accessibilità

- Ogni immagine ha un testo `alt` appropriato.
- Ogni controllo di un form ha un'etichetta.
- I titoli formano uno schema logico.
- Il testo ha un contrasto di colore sufficiente (compito del CSS).
- Tutto funziona con la sola tastiera.
- Gli attributi ARIA (`aria-label`, `aria-expanded`…) colmano le lacune **solo** quando non esiste un elemento nativo. La prima regola di ARIA: preferisci l'HTML nativo.

## Metadati nell'head

```html
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Learn SQL joins — Dev Blog</title>
  <meta name="description" content="A visual explanation of INNER and LEFT JOIN with runnable examples.">
  <link rel="canonical" href="https://example.com/sql-joins">
  <link rel="icon" href="/favicon.svg">
  <meta property="og:title" content="Learn SQL joins">
</head>
```

- `<title>` e `description` sono ciò che di solito mostrano i risultati di ricerca — scrivili per le persone.
- `canonical` indica ai motori di ricerca l'URL preferito per le pagine duplicate.
- I tag Open Graph (`og:`) controllano le anteprime dei link nelle chat e nei social network.

```quiz id=html-sem-q2 type=multiple skill=html-semantics
? Che cosa aiuta i motori di ricerca a capire una pagina? Seleziona tutte le risposte corrette.
+ Un `<title>` descrittivo
+ Un `<meta name="description">`
+ Una gerarchia logica dei titoli
- Usare molti elementi `<div>`
> Titoli, descrizioni e struttura chiari aiutano sia i motori di ricerca sia le persone.
```

```quiz id=html-sem-q3 type=truefalse skill=html-semantics
? Una pagina dovrebbe contenere esattamente un elemento `<main>`.
= true
> `<main>` segna il contenuto principale; i lettori di schermo offrono «vai al contenuto principale» in base a esso.
```

```exercise
html-ex-semantic-page
```

> [!SUMMARY]
> - Usa le aree della pagina: `header`, `nav`, `main`, `article`, `section`, `aside`, `footer`.
> - Gli elementi nativi (pulsanti, etichette, titoli) danno accessibilità gratis; ARIA è l'ultima risorsa.
> - Scrivi un `title` e una `description` significativi; aggiungi canonical e metadati social quando pubblichi.
