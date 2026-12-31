## Every element is a box

Every element is rendered as a rectangular box made of four layers, from the inside out:

1. **Content** — the text or image.
2. **Padding** — space between content and border (takes the background colour).
3. **Border** — a line around the padding.
4. **Margin** — transparent space outside the border, separating the box from its neighbours.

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

## How wide is it?

By default (`box-sizing: content-box`), `width` sets only the **content** width. The box above therefore occupies 200 + 2×20 + 2×4 = **248px**, plus margins. That arithmetic is a constant source of layout bugs, so almost every modern stylesheet starts with:

```css norun
*, *::before, *::after {
  box-sizing: border-box;
}
```

With `border-box`, `width: 200px` means the visible box — content + padding + border — is 200px. Padding eats into the content instead of growing the box.

```quiz id=css-box-q1 type=single skill=css-box
? With the default `content-box`, how wide is `width: 100px; padding: 10px; border: 2px solid;`?
- 100px
- 110px
+ 124px
- 120px
> 100 + 10 + 10 + 2 + 2 = 124. With `border-box` it would be exactly 100px.
```

## Shorthands

Margin and padding accept 1–4 values, clockwise from the top:

| Declaration | Meaning |
|-------------|---------|
| `margin: 10px` | All sides |
| `margin: 10px 20px` | Vertical 10, horizontal 20 |
| `margin: 10px 20px 30px` | Top 10, horizontal 20, bottom 30 |
| `margin: 10px 20px 30px 40px` | Top, right, bottom, left |
| `margin: 0 auto` | Centre a block with a set width |

## Block and inline

- **Block** elements (`div`, `p`, `h1`, `section`, `ul`) start on a new line and stretch to the full width available.
- **Inline** elements (`span`, `a`, `strong`, `code`) flow within text; `width`, `height` and vertical margins don't apply.
- `display: inline-block` flows inline but respects width/height — handy for badges and buttons.

```html
<style>
  .tag { display: inline-block; padding: 2px 8px; border-radius: 999px; background: #e0e7ff; }
  .wide { display: block; background: #fee2e2; }
</style>
<p>Inline: <span class="tag">python</span> <span class="tag">sql</span> in a sentence.</p>
<span class="wide">This span is now a block and fills the line.</span>
```

## Margin collapse

Vertical margins between adjacent blocks **collapse**: two paragraphs with `margin: 20px` are 20px apart, not 40px — the larger margin wins. Padding never collapses, and margins inside flex and grid containers don't collapse either.

> [!MISTAKE] Fighting overflow with fixed heights
> Setting `height` on boxes that contain text causes overflow when the text grows (translations, larger fonts). Let content define height; use `min-height` when needed.

```quiz id=css-box-q2 type=single skill=css-box
? Two stacked paragraphs have `margin-bottom: 30px` and `margin-top: 20px`. How far apart are they?
- 50px
+ 30px
- 20px
> Adjacent vertical margins collapse to the larger one.
```

```quiz id=css-box-q3 type=multiple skill=css-box
? Which are inline by default? Select all that apply.
+ `<a>`
+ `<span>`
- `<p>`
- `<section>`
> Paragraphs and sections are block-level.
```

```exercise
css-ex-box-model
```

> [!SUMMARY]
> - Box = content + padding + border + margin.
> - Use `box-sizing: border-box` so `width` includes padding and border.
> - Shorthands go clockwise from the top; `margin: 0 auto` centres blocks.
> - Block vs inline vs inline-block; vertical margins collapse.
