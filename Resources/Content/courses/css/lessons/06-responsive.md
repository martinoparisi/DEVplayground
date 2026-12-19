## Mobile first

Responsive design adapts a layout to the screen. The robust approach is **mobile first**: write base styles for small screens (usually a single column), then add **media queries** that enhance the layout as space grows.

```html
<style>
  .layout { display: grid; gap: 12px; }
  .layout > * { background: #ecfeff; padding: 12px; }
  @media (min-width: 640px) {
    .layout { grid-template-columns: 200px 1fr; }
  }
</style>
<div class="layout">
  <nav>Navigation</nav>
  <main>On narrow screens this sits below the navigation; from 640px it moves beside it.</main>
</div>
```

Switch between Mobile, Tablet and Desktop in the Web playground to test queries. Remember the viewport meta tag from the HTML course — without it, phones render the page as a zoomed-out desktop page and media queries never trigger.

> [!TIP] Content-driven breakpoints
> Add a breakpoint where *your* layout starts to look wrong, not at specific device widths. Devices change every year; your content doesn't.

## Custom properties

Custom properties (CSS variables) store values for reuse. They are defined with `--name` and read with `var(--name)`, and they cascade and inherit like other properties:

```html
<style>
  :root { --accent: #0e8f7e; --radius: 10px; --space: 12px; }
  .card { border: 2px solid var(--accent); border-radius: var(--radius); padding: var(--space); }
  .card.warning { --accent: #d97706; }
  .card h3 { color: var(--accent); margin: 0 0 6px; }
</style>
<div class="card"><h3>Default</h3>Uses the theme accent.</div>
<div class="card warning" style="margin-top: 8px"><h3>Warning</h3>Overrides the variable locally.</div>
```

Redefining `--accent` on `.warning` changes every place that reads it inside that card — perfect for themes and dark mode:

```css norun
@media (prefers-color-scheme: dark) {
  :root { --bg: #111827; --text: #e5e7eb; }
}
```

## Transitions

A **transition** animates a property when its value changes, for example on hover:

```html
<style>
  .btn {
    background: #0e8f7e; color: white; border: 0; padding: 10px 18px; border-radius: 8px;
    transition: transform 150ms ease, background-color 150ms ease;
  }
  .btn:hover { transform: translateY(-2px); background: #0b7366; }
  @media (prefers-reduced-motion: reduce) {
    .btn { transition: none; }
  }
</style>
<button class="btn">Hover me</button>
```

Animate `transform` and `opacity` when possible: they are cheap for the browser. Always honour `prefers-reduced-motion` — some users get dizzy or nauseous from movement.

```quiz id=css-resp-q1 type=single skill=css-responsive
? In a mobile-first stylesheet, which media query adds a two-column layout for wider screens?
+ `@media (min-width: 768px)`
- `@media (max-width: 768px)`
- `@media (orientation: portrait)`
> Mobile first means base styles for small screens, enhanced with `min-width` queries.
```

```quiz id=css-resp-q2 type=single skill=css-responsive
? `.card { --gap: 4px }` and `:root { --gap: 16px }`. What does `var(--gap)` resolve to inside a `.card`?
+ 4px
- 16px
> Custom properties cascade and inherit; the closer definition wins.
```

```quiz id=css-resp-q3 type=multiple skill=css-responsive
? Good practices for motion? Select all that apply.
+ Prefer animating `transform` and `opacity`
+ Disable or reduce motion under `prefers-reduced-motion: reduce`
- Animate `width` and `top` for smooth effects
> Layout properties trigger expensive re-layouts; transforms don't.
```

```exercise
css-ex-responsive
```

> [!SUMMARY]
> - Mobile first: base styles for small screens, `min-width` media queries to enhance.
> - The viewport meta tag is required for media queries to work on phones.
> - Custom properties (`--x`, `var(--x)`) cascade — great for themes.
> - Transition `transform`/`opacity` and respect `prefers-reduced-motion`.
