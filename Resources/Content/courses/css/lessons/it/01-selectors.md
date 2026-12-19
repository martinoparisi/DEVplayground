## Regole

Una **regola** CSS abbina un **selettore** (quali elementi) a delle **dichiarazioni** (cosa cambiare):

```html
<style>
  p { color: #334155; line-height: 1.6; }
  .note { background: #fef9c3; padding: 8px; }
  #intro { font-size: 1.25rem; }
</style>
<p id="intro">An introduction paragraph.</p>
<p class="note">A highlighted note.</p>
<p>A regular paragraph.</p>
```

Ogni dichiarazione è `proprietà: valore;`. Il CSS può stare in un elemento `<style>`, in un file esterno collegato con `<link rel="stylesheet" href="style.css">` (la scelta normale), o in un attributo `style` (da evitare: difficile da mantenere e con priorità altissima).

## Tipi di selettori

| Selettore | Seleziona |
|----------|---------|
| `p` | Ogni `<p>` (selettore di tipo) |
| `.card` | Gli elementi con `class="card"` |
| `#main` | L'elemento con `id="main"` |
| `a[href^="https"]` | I link il cui `href` inizia con https |
| `nav a` | Gli `<a>` ovunque dentro un `<nav>` (discendente) |
| `ul > li` | I `<li>` figli diretti di un `<ul>` |
| `h2 + p` | Un `<p>` subito dopo un `<h2>` |
| `a:hover`, `input:focus` | Elementi in uno stato (pseudo-classi) |
| `li:first-child`, `li:nth-child(2n)` | Elementi per posizione |
| `p::first-line`, `.req::after` | Parti di elementi (pseudo-elementi) |

```html
<style>
  nav a { color: teal; text-decoration: none; }
  nav a:hover { text-decoration: underline; }
  li:nth-child(odd) { background: #f1f5f9; }
  .required::after { content: " *"; color: crimson; }
</style>
<nav><a href="#">Home</a> · <a href="#">Docs</a></nav>
<ul><li>One</li><li>Two</li><li>Three</li></ul>
<label class="required">Email</label>
```

## La cascata

Quando più regole impostano la stessa proprietà su un elemento, è la **cascata** a decidere quale vince:

1. **Importanza** — le dichiarazioni `!important` battono quelle normali (evitalo, salvo come ultima risorsa).
2. **Specificità** — vince il selettore più specifico.
3. **Ordine nel sorgente** — a parità di specificità, vince la regola che compare **dopo**.

La **specificità** si conta come tre numeri (id, classi/attributi/pseudo-classi, tipi/pseudo-elementi):

| Selettore | Specificità |
|----------|-------------|
| `p` | (0, 0, 1) |
| `.note` | (0, 1, 0) |
| `p.note` | (0, 1, 1) |
| `#intro` | (1, 0, 0) |
| `nav a:hover` | (0, 1, 2) |

Si confronta da sinistra: un id batte qualsiasi numero di classi.

```html
<style>
  #title { color: green; }
  .heading { color: red; }
  h1 { color: blue; }
</style>
<h1 id="title" class="heading">Which colour am I?</h1>
```

È verde: `#title` ha la specificità più alta, indipendentemente dall'ordine.

```quiz id=css-sel-q1 type=single skill=css-cascade
? Quale dichiarazione vince per `<p class="intro">`?
~~~
p.intro { color: red; }
.intro { color: blue; }
~~~
+ red — `p.intro` (0,1,1) è più specifico di `.intro` (0,1,0)
- blue — viene dopo
> L'ordine nel sorgente decide solo tra specificità uguali.
```

## Ereditarietà

Alcune proprietà — soprattutto quelle del testo, come `color`, `font-family` e `line-height` — vengono **ereditate** dai discendenti. Le proprietà di layout come `padding`, `border` e `width` no. Per questo impostare `font-family` una volta sul `body` dà stile a tutta la pagina.

> [!TIP] Tieni bassa la specificità
> Dai stile soprattutto con classi singole (`.card`, `.card-title`). Una specificità bassa e piatta rende le regole facili da sovrascrivere in seguito; id e catene lunghe creano «guerre di specificità».

```quiz id=css-sel-q2 type=single skill=css-cascade
? `ul > li` seleziona…
+ gli elementi `<li>` figli diretti di un `<ul>`
- ogni `<li>` dentro un `<ul>`, a qualsiasi profondità
- il primo `<li>` di ogni lista
> `>` è il combinatore figlio; uno spazio significa qualsiasi discendente.
```

```quiz id=css-sel-q3 type=multiple skill=css-cascade
? Quali proprietà vengono ereditate per default? Seleziona tutte le risposte corrette.
+ `color`
+ `font-family`
- `border`
- `margin`
> Le proprietà del testo si ereditano; quelle del box no.
```

```exercise
css-ex-specificity
```

> [!SUMMARY]
> - Una regola = selettore + dichiarazioni; preferisci i fogli di stile esterni.
> - Selettori: tipo, classe, id, attributo, combinatori, pseudo-classi, pseudo-elementi.
> - La cascata: importanza → specificità (id, classi, tipi) → ordine nel sorgente.
> - Le proprietà del testo si ereditano; quelle del box no.
