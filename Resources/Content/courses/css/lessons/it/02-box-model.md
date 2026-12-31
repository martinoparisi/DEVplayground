## Ogni elemento è un box

Ogni elemento viene disegnato come un box rettangolare fatto di quattro strati, dall'interno verso l'esterno:

1. **Contenuto** — il testo o l'immagine.
2. **Padding** — lo spazio tra contenuto e bordo (prende il colore di sfondo).
3. **Bordo** — una linea attorno al padding.
4. **Margine** — spazio trasparente fuori dal bordo, che separa il box dai vicini.

```html
<style>
  .box {
    width: 200px;
    padding: 20px;
    border: 4px solid teal;
    margin: 16px;
    background: #ccfbf1;
  }
</style>
<div class="box">Content</div>
<p>Open the Web Inspector in the playground preview to see each layer.</p>
```

## Quanto è largo?

Per default (`box-sizing: content-box`), `width` imposta solo la larghezza del **contenuto**. Il box qui sopra occupa quindi 200 + 2×20 + 2×4 = **248px**, più i margini. Questi calcoli sono una fonte continua di bug di layout, così quasi ogni foglio di stile moderno inizia con:

```css norun
*, *::before, *::after {
  box-sizing: border-box;
}
```

Con `border-box`, `width: 200px` significa che il box visibile — contenuto + padding + bordo — è di 200px. Il padding riduce il contenuto invece di allargare il box.

```quiz id=css-box-q1 type=single skill=css-box
? Con il `content-box` predefinito, quanto è largo `width: 100px; padding: 10px; border: 2px solid;`?
- 100px
- 110px
+ 124px
- 120px
> 100 + 10 + 10 + 2 + 2 = 124. Con `border-box` sarebbe esattamente 100px.
```

## Forme abbreviate

Margin e padding accettano da 1 a 4 valori, in senso orario a partire dall'alto:

| Dichiarazione | Significato |
|-------------|---------|
| `margin: 10px` | Tutti i lati |
| `margin: 10px 20px` | Verticale 10, orizzontale 20 |
| `margin: 10px 20px 30px` | Sopra 10, orizzontale 20, sotto 30 |
| `margin: 10px 20px 30px 40px` | Sopra, destra, sotto, sinistra |
| `margin: 0 auto` | Centra un blocco con una larghezza impostata |

## Blocco e in linea

- Gli elementi **di blocco** (`div`, `p`, `h1`, `section`, `ul`) iniziano su una nuova riga e si allargano a tutta la larghezza disponibile.
- Gli elementi **in linea** (`span`, `a`, `strong`, `code`) scorrono dentro il testo; `width`, `height` e i margini verticali non si applicano.
- `display: inline-block` scorre in linea ma rispetta larghezza/altezza — comodo per badge e pulsanti.

```html
<style>
  .tag { display: inline-block; padding: 2px 8px; border-radius: 999px; background: #e0e7ff; }
  .wide { display: block; background: #fee2e2; }
</style>
<p>Inline: <span class="tag">python</span> <span class="tag">sql</span> in a sentence.</p>
<span class="wide">This span is now a block and fills the line.</span>
```

## Il collasso dei margini

I margini verticali tra blocchi adiacenti **collassano**: due paragrafi con `margin: 20px` distano 20px, non 40px — vince il margine più grande. Il padding non collassa mai, e nemmeno i margini dentro i contenitori flex e grid.

> [!MISTAKE] Combattere l'overflow con altezze fisse
> Impostare `height` su box che contengono testo provoca overflow quando il testo cresce (traduzioni, font più grandi). Lascia che sia il contenuto a definire l'altezza; usa `min-height` quando serve.

```quiz id=css-box-q2 type=single skill=css-box
? Due paragrafi impilati hanno `margin-bottom: 30px` e `margin-top: 20px`. Quanto distano?
- 50px
+ 30px
- 20px
> I margini verticali adiacenti collassano su quello più grande.
```

```quiz id=css-box-q3 type=multiple skill=css-box
? Quali sono in linea per default? Seleziona tutte le risposte corrette.
+ `<a>`
+ `<span>`
- `<p>`
- `<section>`
> Paragrafi e section sono elementi di blocco.
```

```exercise
css-ex-box-model
```

> [!SUMMARY]
> - Box = contenuto + padding + bordo + margine.
> - Usa `box-sizing: border-box` così `width` include padding e bordo.
> - Le forme abbreviate vanno in senso orario dall'alto; `margin: 0 auto` centra i blocchi.
> - Blocco, in linea e inline-block; i margini verticali collassano.
