## Unità di misura

| Unità | Relativa a | Uso tipico |
|------|-------------|-------------|
| `px` | Niente — un pixel CSS fisso | Bordi, piccoli dettagli |
| `rem` | La dimensione del font della radice (`html`), di solito 16px | Dimensioni del testo, spaziature |
| `em` | La dimensione del font dell'elemento stesso | Padding che scala con il testo di un pulsante |
| `%` | La dimensione del genitore | Larghezze nei layout fluidi |
| `vw`, `vh` | L'1% di larghezza/altezza del viewport | Sezioni a tutto schermo |
| `ch` | La larghezza del carattere «0» | Lunghezze di riga leggibili (`max-width: 65ch`) |

`rem` rispetta la dimensione del font impostata dall'utente nel browser — una caratteristica di accessibilità importante — ed è per questo che è preferito per il testo.

```html
<style>
  html { font-size: 100%; }
  .article { max-width: 60ch; font-size: 1.125rem; line-height: 1.6; }
  .article h2 { font-size: 1.5rem; margin: 2rem 0 0.5rem; }
  .button { font-size: 1rem; padding: 0.5em 1em; }
  .button.large { font-size: 1.25rem; }
</style>
<div class="article">
  <h2>Readable text</h2>
  <p>Lines between 45 and 75 characters are comfortable to read. The ch unit makes that easy to express.</p>
</div>
<button class="button">Normal</button> <button class="button large">Large (padding scales with em)</button>
```

## Colore

```css norun
color: #0e8f7e;                 /* hex */
color: rgb(14 143 126);         /* red green blue */
color: rgb(14 143 126 / 50%);   /* with transparency */
color: hsl(172 82% 31%);        /* hue saturation lightness */
background: oklch(70% 0.12 180);/* perceptually uniform (modern) */
```

HSL è comodo per creare varianti: tieni la tinta e cambia la luminosità. Il testo deve avere abbastanza **contrasto** con lo sfondo — le WCAG chiedono almeno 4.5:1 per il testo normale. Il grigio chiaro su bianco è l'errore di accessibilità più comune del web.

## Font

```html
<style>
  body { font-family: system-ui, -apple-system, "Segoe UI", sans-serif; }
  code { font-family: ui-monospace, "SF Mono", Menlo, monospace; }
  .lead { font-size: 1.25rem; font-weight: 300; letter-spacing: 0.01em; }
  .caps { text-transform: uppercase; font-size: 0.8rem; font-weight: 600; color: hsl(215 16% 47%); }
</style>
<p class="caps">Chapter 3</p>
<p class="lead">A font stack lists fallbacks: if the first font isn't available, the browser tries the next.</p>
<p>Inline <code>code</code> uses a monospace stack.</p>
```

Proprietà principali: `font-family` (una serie di alternative che termina con una famiglia generica), `font-size`, `font-weight` (100–900), `line-height` (i valori senza unità come `1.5` scalano con la dimensione del font), `letter-spacing`, `text-align`, `text-transform`.

```quiz id=css-type-q1 type=single skill=css-type
? Il font della radice è di 16px. Un elemento ha `font-size: 20px; padding: 1em 2rem;`. Quanto vale il suo padding orizzontale?
- 20px
- 40px
+ 32px
- 16px
> `rem` usa la dimensione della radice: 2 × 16 = 32px. (L'`1em` verticale sarebbe 20px.)
```

```quiz id=css-type-q2 type=single skill=css-type
? Perché preferire `rem` a `px` per le dimensioni del testo?
+ Rispetta la dimensione del font preferita dall'utente nel browser
- Si disegna più velocemente
- È obbligatorio per Flexbox
> Chi ingrandisce il font predefinito ottiene testo più grande ovunque tu abbia usato `rem`.
```

```quiz id=css-type-q3 type=truefalse skill=css-type
? `line-height: 1.5` (senza unità) in genere è meglio di `line-height: 24px`.
= true
> Un valore senza unità scala con la dimensione del font di ogni elemento; un valore fisso in px no.
```

```exercise
css-ex-typography
```

> [!SUMMARY]
> - Usa `rem` per testo e spaziature, `em` per ciò che scala con il testo locale, `ch` per la lunghezza delle righe.
> - Colori: esadecimale, `rgb()`, `hsl()`; controlla il contrasto (≥ 4.5:1 per il testo normale).
> - Le serie di font terminano con una famiglia generica; una `line-height` senza unità intorno a 1.5 si legge bene.
