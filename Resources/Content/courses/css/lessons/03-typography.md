## Units

| Unit | Relative to | Typical use |
|------|-------------|-------------|
| `px` | Nothing — a fixed CSS pixel | Borders, small details |
| `rem` | The root (`html`) font size, usually 16px | Font sizes, spacing |
| `em` | The element's own font size | Padding that scales with a button's text |
| `%` | The parent's size | Widths in fluid layouts |
| `vw`, `vh` | 1% of the viewport width/height | Full-screen sections |
| `ch` | Width of the "0" character | Readable line lengths (`max-width: 65ch`) |

`rem` respects the user's browser font-size setting — an important accessibility feature — which is why it is preferred for text.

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

## Colour

```css norun
color: #0e8f7e;                 /* hex */
color: rgb(14 143 126);         /* red green blue */
color: rgb(14 143 126 / 50%);   /* with transparency */
color: hsl(172 82% 31%);        /* hue saturation lightness */
background: oklch(70% 0.12 180);/* perceptually uniform (modern) */
```

HSL is convenient for creating variations: keep the hue, change the lightness. Text must have enough **contrast** with its background — WCAG asks for at least 4.5:1 for body text. Light grey on white is the most common accessibility failure on the web.

## Fonts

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

Key properties: `font-family` (a stack of fallbacks ending in a generic family), `font-size`, `font-weight` (100–900), `line-height` (unitless values like `1.5` scale with the font size), `letter-spacing`, `text-align`, `text-transform`.

```quiz id=css-type-q1 type=single skill=css-type
? The root font size is 16px. An element has `font-size: 20px; padding: 1em 2rem;`. What is its horizontal padding?
- 20px
- 40px
+ 32px
- 16px
> `rem` uses the root size: 2 × 16 = 32px. (The vertical `1em` would be 20px.)
```

```quiz id=css-type-q2 type=single skill=css-type
? Why prefer `rem` over `px` for font sizes?
+ It respects the user's preferred browser font size
- It renders faster
- It is required for Flexbox
> Users who enlarge their default font get larger text everywhere you used `rem`.
```

```quiz id=css-type-q3 type=truefalse skill=css-type
? `line-height: 1.5` (unitless) is generally better than `line-height: 24px`.
= true
> A unitless value scales with each element's font size; a fixed px value doesn't.
```

```exercise
css-ex-typography
```

> [!SUMMARY]
> - Use `rem` for type and spacing, `em` for things that scale with local text, `ch` for line length.
> - Colours: hex, `rgb()`, `hsl()`; check contrast (≥ 4.5:1 for body text).
> - Font stacks end with a generic family; unitless `line-height` around 1.5 reads well.
