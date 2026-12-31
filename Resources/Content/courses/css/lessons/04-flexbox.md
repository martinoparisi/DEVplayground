## One-dimensional layout

**Flexbox** arranges a container's children along one axis — a row or a column — and distributes space between them. Make an element a flex container with `display: flex`; its direct children become **flex items**.

```html
<style>
  .toolbar { display: flex; gap: 8px; padding: 8px; background: #f1f5f9; }
  .toolbar button { padding: 6px 12px; }
</style>
<div class="toolbar">
  <button>Bold</button><button>Italic</button><button>Link</button>
</div>
```

`gap` sets space between items — no margin hacks needed.

## Main axis and cross axis

`flex-direction` sets the **main axis** (`row` by default, or `column`). The **cross axis** is perpendicular.

- `justify-content` aligns items along the **main** axis: `flex-start`, `center`, `flex-end`, `space-between`, `space-around`, `space-evenly`.
- `align-items` aligns them along the **cross** axis: `stretch` (default), `flex-start`, `center`, `flex-end`, `baseline`.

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
? In a `flex-direction: column` container, which property centres items **horizontally**?
- `justify-content: center`
+ `align-items: center`
> In a column, the main axis is vertical, so the horizontal axis is the cross axis — controlled by `align-items`.
```

## Growing and shrinking

The `flex` shorthand on items sets how they **grow** and **shrink** relative to each other and their starting size:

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

`flex: 1` is the everyday tool: "share the remaining space equally". `flex: 2` on one item gives it twice the share.

## Wrapping

By default, items stay on one line and shrink. `flex-wrap: wrap` lets them flow onto new lines — a simple responsive pattern:

```html
<style>
  .chips { display: flex; flex-wrap: wrap; gap: 6px; max-width: 260px; }
  .chips span { padding: 4px 10px; border-radius: 999px; background: #ede9fe; }
</style>
<div class="chips"><span>python</span><span>javascript</span><span>sql</span><span>css</span><span>git</span><span>html</span></div>
```

> [!TIP] Flexbox or Grid?
> Flexbox lays out **one dimension** where content size drives the layout (toolbars, nav bars, centring, rows of chips). Grid controls **two dimensions** where the layout drives content (page layouts, card grids).

```quiz id=css-flex-q2 type=single skill=css-flex
? Three items have `flex: 1`, `flex: 1` and `flex: 2` in a 400px container (no gaps, zero basis). How wide is the last one?
- 133px
+ 200px
- 100px
> Shares are 1 + 1 + 2 = 4; the last item gets 2/4 of 400px.
```

```quiz id=css-flex-q3 type=multiple skill=css-flex
? Which properties go on the flex **container**? Select all that apply.
+ `justify-content`
+ `flex-wrap`
+ `gap`
- `flex: 1`
> `flex` (grow/shrink/basis) is set on items.
```

```exercise
css-ex-flex-nav
```

> [!SUMMARY]
> - `display: flex` + `gap` for one-dimensional layouts.
> - `justify-content` = main axis, `align-items` = cross axis; `flex-direction` swaps them.
> - `flex: 1` makes items share remaining space; `flex-wrap: wrap` allows multiple lines.
