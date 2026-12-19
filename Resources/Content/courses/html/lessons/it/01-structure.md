## Che cos'è l'HTML

HTML (HyperText Markup Language) descrive la **struttura e il significato** di una pagina web: questo è un titolo, questo è un paragrafo, questo è un link. Non è un linguaggio di programmazione — non ha variabili né cicli — ma ogni pagina web, app e template email è costruita su di esso. Come appaiono le cose è compito del CSS; come si comportano, di JavaScript.

## Elementi, tag e attributi

Un **elemento** di solito è formato da un tag di apertura, un contenuto e un tag di chiusura:

```html
<p>This is a <strong>paragraph</strong> with an <a href="https://developer.mozilla.org">important link</a>.</p>
```

- `<p>` … `</p>` sono i **tag**; insieme al contenuto formano l'elemento.
- `href="…"` è un **attributo**: un'informazione in più scritta dentro il tag di apertura come `nome="valore"`.
- Gli elementi si **annidano**: `<strong>` e `<a>` stanno dentro `<p>`. Devono chiudersi nell'ordine inverso di apertura.

Alcuni elementi sono **vuoti** (void) — non hanno contenuto né tag di chiusura, come `<img>`, `<br>` e `<input>`.

## Lo scheletro del documento

Ogni pagina HTML5 inizia nello stesso modo. Premi **Anteprima** e modifica il testo:

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>My first page</title>
</head>
<body>
  <h1>My first page</h1>
  <p>Everything visible goes inside the body.</p>
</body>
</html>
```

| Parte | Scopo |
|------|---------|
| `<!doctype html>` | Dice al browser di usare la modalità standard moderna |
| `<html lang="en">` | Elemento radice; `lang` aiuta lettori di schermo e traduzione |
| `<head>` | Informazioni *sulla* pagina: titolo, set di caratteri, stili |
| `<meta charset="utf-8">` | Visualizzazione corretta di accenti e simboli |
| `<meta name="viewport">` | Fa scalare bene la pagina sui telefoni |
| `<title>` | Testo nella scheda del browser, nei preferiti e nei risultati di ricerca |
| `<body>` | Tutto ciò che vede l'utente |

```quiz id=html-str-q1 type=single skill=html-structure
? Dove va l'elemento `<title>`?
+ Dentro `<head>`
- Dentro `<body>`, prima di `<h1>`
- Prima di `<!doctype html>`
- Ovunque
> `<head>` contiene i metadati come il titolo; viene mostrato nella scheda, non nella pagina.
```

## Titoli

Da `<h1>` a `<h6>` si crea una gerarchia come i capitoli e le sezioni di un libro. Usa un solo `<h1>` per l'argomento principale della pagina e non saltare livelli per motivi di stile — chi usa un lettore di schermo naviga per titoli, e i motori di ricerca li usano per capire la pagina.

```html
<h1>Pasta recipes</h1>
<h2>Carbonara</h2>
<h3>Ingredients</h3>
<h3>Method</h3>
<h2>Cacio e pepe</h2>
```

> [!MISTAKE] Scegliere i titoli in base alla dimensione
> Prendere `<h4>` perché «sembra più piccolo» rompe lo schema. Scegli il livello in base alla struttura; cambia la dimensione con il CSS.

## Spazi e commenti

I browser comprimono serie di spazi e a capo in un solo spazio, quindi indentare il tuo HTML non cambia la pagina. I commenti sono scritti come `<!-- questo -->` e non vengono mostrati.

```html
<p>These     words
   are on     one line.</p>
<!-- This comment is invisible -->
```

```quiz id=html-str-q2 type=multiple skill=html-structure
? Quali affermazioni sono vere? Seleziona tutte le risposte corrette.
+ `<img>` è un elemento vuoto senza tag di chiusura
+ Gli attributi si scrivono nel tag di apertura
- Gli spazi in più nel sorgente HTML compaiono nella pagina
- L'HTML decide colori e font
> Gli spazi vengono compressi; l'aspetto è compito del CSS.
```

```quiz id=html-str-q3 type=single skill=html-structure
? Una pagina sulle biciclette ha un `<h1>`. Una sezione sui freni dovrebbe usare…
+ `<h2>`
- `<h4>`, perché è più piccolo
- Un altro `<h1>`
> Le sottosezioni dell'argomento principale stanno al livello subito sotto.
```

```exercise
html-ex-skeleton
```

> [!SUMMARY]
> - Elementi = tag + contenuto; gli attributi aggiungono informazioni; gli elementi si annidano.
> - Ogni pagina: doctype, `html` con `lang`, `head` (charset, viewport, title), `body`.
> - Usa i titoli come una gerarchia, con un solo `<h1>` per pagina.
