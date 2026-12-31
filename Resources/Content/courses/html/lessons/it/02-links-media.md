## Testo con un significato

Scegli gli elementi in base al **significato**, non all'aspetto:

```html
<p>Paragraphs hold blocks of text.</p>
<p><strong>Strong</strong> marks importance; <em>em</em> marks emphasis.</p>
<p>Use <code>console.log()</code> for code and <kbd>⌘</kbd> + <kbd>R</kbd> for keys.</p>
<blockquote cite="https://example.com">A quotation from another source.</blockquote>
<p>Line one<br>Line two in the same paragraph (an address, a poem).</p>
```

Esistono anche `<b>` e `<i>`, ma cambiano solo lo stile; `<strong>` ed `<em>` hanno un significato che i lettori di schermo possono trasmettere.

## Link

L'elemento `<a>` (ancora) con un `href` crea un link:

```html
<p>
  <a href="https://www.w3.org/">Absolute URL</a> ·
  <a href="about.html">Relative: a file next to this page</a> ·
  <a href="#contact">Jump to a section</a> ·
  <a href="mailto:hello@example.com">Email</a>
</p>
<h2 id="contact">Contact</h2>
```

- Gli URL **assoluti** includono schema e host (`https://…`).
- Gli URL **relativi** si risolvono a partire dalla posizione della pagina corrente (`images/logo.png`, `../index.html`).
- `#id` porta all'elemento con quell'`id` nella pagina.

Il testo del link deve avere senso anche fuori contesto. «Clicca qui» non significa nulla nell'elenco dei link di un lettore di schermo; «Scarica l'orario 2026 (PDF)» sì.

> [!NOTE] Aprire una nuova scheda
> `target="_blank"` apre una nuova scheda. Usalo con parsimonia: gli utenti possono sempre scegliere da soli di aprire i link in nuove schede.

```quiz id=html-link-q1 type=single skill=html-content
? Una pagina in `/docs/guide.html` ha un link a `img/a.png`. Quale file richiede il browser?
- `/img/a.png`
+ `/docs/img/a.png`
- `/docs/guide.html/img/a.png`
> Gli URL relativi si risolvono a partire dalla cartella che contiene la pagina corrente.
```

## Immagini

`<img>` è un elemento vuoto con due attributi essenziali:

```html
<img src="https://upload.wikimedia.org/wikipedia/commons/thumb/c/c3/Python-logo-notext.svg/120px-Python-logo-notext.svg.png"
     alt="Python logo: two interlocking snakes, blue and yellow"
     width="120" height="120">
```

- `src` è l'URL dell'immagine.
- `alt` è il **testo alternativo** letto dai lettori di schermo e mostrato se l'immagine non si carica. Descrivi lo scopo dell'immagine. Le immagini puramente decorative ricevono un `alt=""` vuoto, così vengono saltate.
- `width` e `height` permettono al browser di riservare lo spazio prima che l'immagine si carichi, evitando che il layout salti.

(Questa anteprima ha bisogno di internet per caricare l'immagine remota; nota come il testo `alt` ne prende il posto quando non può.)

## Figure

`<figure>` raggruppa un'immagine (o codice, un grafico…) con la sua didascalia:

```html
<figure>
  <img src="chart.png" alt="Bar chart: study minutes rising from 10 to 45 over a week">
  <figcaption>Study time in the first week.</figcaption>
</figure>
```

```quiz id=html-link-q2 type=single skill=html-content
? Il miglior testo `alt` per la foto del prodotto in vendita?
- `alt="image"`
- `alt="photo.jpg"`
+ `alt="Red waterproof hiking jacket with hood, front view"`
- Nessun attributo `alt`
> Descrivi ciò che un utente vedente capirebbe dall'immagine. Nomi di file e «image» non aggiungono nulla.
```

```quiz id=html-link-q3 type=multiple skill=html-content
? Quali elementi esprimono un significato (semantica) e non solo uno stile? Seleziona tutte le risposte corrette.
+ `<strong>`
+ `<em>`
- `<b>`
+ `<code>`
> `<b>` rende solo il testo in grassetto. Gli altri dicono alle tecnologie assistive *che cosa* è il testo.
```

```exercise
html-ex-profile-card
```

> [!SUMMARY]
> - Scegli gli elementi di testo per significato: `p`, `strong`, `em`, `code`, `blockquote`.
> - `<a href>` collega destinazioni assolute, relative o interne alla pagina (`#id`); scrivi testi dei link descrittivi.
> - `<img>` richiede `src` e un `alt` significativo; aggiungi `width`/`height`.
> - `<figure>` + `<figcaption>` danno una didascalia ai contenuti multimediali.
