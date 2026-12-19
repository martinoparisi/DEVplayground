---
id: css-ex-specificity
title: Why isn't it red?
kind: fix
difficulty: beginner
runtime: web
lesson: css-selectors
skills: css-cascade
---
## Description
The paragraph with class `highlight` should be **crimson**, but it stays grey. Other paragraphs must stay grey.

Fix `style.css` **without** using `!important` and without editing the HTML. Work out which rule wins and why.

## Objective
Reason about specificity instead of forcing styles.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Specificity</title><link rel="stylesheet" href="style.css"></head>
<body>
  <div id="content">
    <p>A normal paragraph.</p>
    <p class="highlight">This one should be crimson.</p>
  </div>
</body>
</html>
```
```css file=style.css
#content p {
  color: gray;
}

.highlight {
  color: crimson;
}
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Specificity</title><link rel="stylesheet" href="style.css"></head>
<body>
  <div id="content">
    <p>A normal paragraph.</p>
    <p class="highlight">This one should be crimson.</p>
  </div>
</body>
</html>
```
```css file=style.css
#content p {
  color: gray;
}

#content .highlight {
  color: crimson;
}
```

## Explanation
`#content p` has specificity (1,0,1); `.highlight` only (0,1,0), so grey wins even though `.highlight` comes later. `#content .highlight` is (1,1,0), which beats (1,0,1). An even better long-term fix is to avoid the id in the first rule (e.g. `.content p`), keeping specificity low.

## Hints
1. Compute the specificity of both selectors as (ids, classes, types).
2. Source order only matters when specificity is equal.
3. Give the highlight rule more specificity, e.g. `#content .highlight`.

## Tests
```test name="Highlight is crimson"
getComputedStyle(document.querySelector(".highlight")).color === "rgb(220, 20, 60)"
```
```test name="Other paragraphs stay grey"
getComputedStyle(document.querySelector("#content p:not(.highlight)")).color === "rgb(128, 128, 128)"
```

## Checks
- forbid `!important` Solve it with specificity, not !important.
