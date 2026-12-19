---
id: css-ex-typography
title: Readable article
kind: write
difficulty: beginner
runtime: web
lesson: css-typography
skills: css-type
---
## Description
Make the article comfortable to read by editing `style.css`:

- paragraphs at `1.125rem` (18px with the default root size);
- a **unitless** line height between 1.5 and 1.7;
- the article's width limited to a readable line length (use `ch`, e.g. `max-width: 65ch`) and centred;
- the `h1` at `2rem`.

Use `rem` (not `px`) for the font sizes.

## Objective
Apply readable typography with relative units.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Article</title><link rel="stylesheet" href="style.css"></head>
<body>
  <article>
    <h1>On readable text</h1>
    <p>Long lines are tiring: the eye struggles to find the start of the next line. Typographers recommend roughly 45 to 75 characters per line, generous line spacing and a comfortable font size. CSS gives us the tools to express all three directly.</p>
    <p>Relative units such as rem respect the reader's browser settings, so the text grows when the reader asks for larger text.</p>
  </article>
</body>
</html>
```
```css file=style.css
body {
  font-family: system-ui, sans-serif;
}
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Article</title><link rel="stylesheet" href="style.css"></head>
<body>
  <article>
    <h1>On readable text</h1>
    <p>Long lines are tiring: the eye struggles to find the start of the next line. Typographers recommend roughly 45 to 75 characters per line, generous line spacing and a comfortable font size. CSS gives us the tools to express all three directly.</p>
    <p>Relative units such as rem respect the reader's browser settings, so the text grows when the reader asks for larger text.</p>
  </article>
</body>
</html>
```
```css file=style.css
body {
  font-family: system-ui, sans-serif;
}

article {
  max-width: 65ch;
  margin: 0 auto;
}

article h1 {
  font-size: 2rem;
}

article p {
  font-size: 1.125rem;
  line-height: 1.6;
}
```

## Explanation
`rem` sizes follow the user's preferred font size; a unitless `line-height` scales with each element; `ch` expresses line length in characters.

## Hints
1. Select paragraphs inside the article: `article p { ... }`.
2. `line-height: 1.6` (no unit) and `font-size: 1.125rem`.
3. `max-width: 65ch; margin: 0 auto;` on the article.

## Tests
```test name="Paragraph size 18px"
getComputedStyle(document.querySelector("article p")).fontSize === "18px"
```
```test name="Comfortable line height"
(() => { const s = getComputedStyle(document.querySelector("article p")); const r = parseFloat(s.lineHeight) / parseFloat(s.fontSize); return r >= 1.5 && r <= 1.7; })()
```
```test name="Heading 32px"
getComputedStyle(document.querySelector("h1")).fontSize === "32px"
```
```test name="Limited and centred width"
(() => { const r = document.querySelector("article").getBoundingClientRect(); return r.width < 800 && r.width > 300 && Math.abs((r.left + r.right) / 2 - document.documentElement.clientWidth / 2) < 2; })()
```

## Checks
- require `\d(\.\d+)?rem` Use rem for font sizes.
- require `\dch` Limit the line length with the ch unit.
