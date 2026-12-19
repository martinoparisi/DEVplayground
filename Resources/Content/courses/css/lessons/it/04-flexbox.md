## Layout a una dimensione

**Flexbox** dispone i figli di un contenitore lungo un asse — una riga o una colonna — e distribuisce lo spazio tra di loro. Rendi un elemento un contenitore flex con `display: flex`; i suoi figli diretti diventano **elementi flex**.

```html
<style>
  .toolbar { display: flex; gap: 8px; padding: 8px; background: #f1f5f9; }
  .toolbar button { padding: 6px 12px; }
</style>
<div class="toolbar">
  <button>Bold</button><button>Italic</button><button>Link</button>
</div>
```

`gap` imposta lo spazio tra gli elementi — senza trucchi con i margini.

## Asse principale e asse trasversale

`flex-direction` imposta l'**asse principale** (`row` per default, oppure `column`). L'**asse trasversale** è perpendicolare.

- `justify-content` allinea gli elementi lungo l'asse **principale**: `flex-start`, `center`, `flex-end`, `space-between`, `space-around`, `space-evenly`.
- `align-items` li allinea lungo l'asse **trasversale**: `stretch` (predefinito), `flex-start`, `center`, `flex-end`, `baseline`.

```html
<style>
  .nav { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; background: #0f172a; color: white; }
  .nav ul { display: flex; gap: 16px; list-style: none; margin: 0; padding: 0; }
  .nav a { color: #5eead4; }
  .center { display: flex; justify-content: center; align-items: center; height: 120px; border: 1px dashed #94a3b8; margin-top: 12px; }
</style>
<header class="nav">
  <strong>Logo</strong>
  <ul><li><a href="#">Docs</a></li><li><a href="#">Blog</a></li></ul>
</header>
<div class="center">Perfectly centred</div>
```

```quiz id=css-flex-q1 type=single skill=css-flex
? In un contenitore con `flex-direction: column`, quale proprietà centra gli elementi **orizzontalmente**?
- `justify-content: center`
+ `align-items: center`
> In una colonna l'asse principale è verticale, quindi quello orizzontale è l'asse trasversale — controllato da `align-items`.
```

## Crescere e restringersi

La forma abbreviata `flex` sugli elementi imposta come **crescono** e si **restringono** rispetto agli altri e alla loro dimensione iniziale:

```html
<style>
  .row { display: flex; gap: 8px; }
  .row > * { padding: 12px; background: #e0f2fe; }
  .sidebar { flex: 0 0 160px; }   /* don't grow, don't shrink, 160px */
  .main { flex: 1; }              /* take all remaining space */
</style>
<div class="row">
  <aside class="sidebar">Sidebar 160px</aside>
  <section class="main">Main grows to fill the rest</section>
</div>
```

`flex: 1` è lo strumento di tutti i giorni: «dividi in parti uguali lo spazio rimanente». `flex: 2` su un elemento gli dà una quota doppia.

## Andare a capo

Per default gli elementi restano su una riga e si restringono. `flex-wrap: wrap` li fa scorrere su nuove righe — uno schema responsive semplice:

```html
<style>
  .chips { display: flex; flex-wrap: wrap; gap: 6px; max-width: 260px; }
  .chips span { padding: 4px 10px; border-radius: 999px; background: #ede9fe; }
</style>
<div class="chips"><span>python</span><span>javascript</span><span>sql</span><span>css</span><span>git</span><span>html</span></div>
```

> [!TIP] Flexbox o Grid?
> Flexbox impagina in **una dimensione** quando è la dimensione del contenuto a guidare il layout (barre degli strumenti, barre di navigazione, centrature, file di chip). Grid controlla **due dimensioni** quando è il layout a guidare il contenuto (layout di pagina, griglie di schede).

```quiz id=css-flex-q2 type=single skill=css-flex
? Tre elementi hanno `flex: 1`, `flex: 1` e `flex: 2` in un contenitore di 400px (senza gap, base zero). Quanto è largo l'ultimo?
- 133px
+ 200px
- 100px
> Le quote sono 1 + 1 + 2 = 4; l'ultimo elemento riceve 2/4 di 400px.
```

```quiz id=css-flex-q3 type=multiple skill=css-flex
? Quali proprietà vanno sul **contenitore** flex? Seleziona tutte le risposte corrette.
+ `justify-content`
+ `flex-wrap`
+ `gap`
- `flex: 1`
> `flex` (crescita/restringimento/base) si imposta sugli elementi.
```

```exercise
css-ex-flex-nav
```

> [!SUMMARY]
> - `display: flex` + `gap` per i layout a una dimensione.
> - `justify-content` = asse principale, `align-items` = asse trasversale; `flex-direction` li scambia.
> - `flex: 1` fa dividere agli elementi lo spazio rimanente; `flex-wrap: wrap` permette più righe.
