## Rules

A CSS **rule** pairs a **selector** (which elements) with **declarations** (what to change):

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

Each declaration is `property: value;`. CSS can live in a `<style>` element, in an external file linked with `<link rel="stylesheet" href="style.css">` (the normal choice), or in a `style` attribute (avoid: hard to maintain and very high priority).

## Selector types

| Selector | Matches |
|----------|---------|
| `p` | Every `<p>` (type selector) |
| `.card` | Elements with `class="card"` |
| `#main` | The element with `id="main"` |
| `a[href^="https"]` | Links whose `href` starts with https |
| `nav a` | `<a>` anywhere inside a `<nav>` (descendant) |
| `ul > li` | `<li>` that are direct children of a `<ul>` |
| `h2 + p` | A `<p>` immediately after an `<h2>` |
| `a:hover`, `input:focus` | Elements in a state (pseudo-classes) |
| `li:first-child`, `li:nth-child(2n)` | Elements by position |
| `p::first-line`, `.req::after` | Parts of elements (pseudo-elements) |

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

## The cascade

When several rules set the same property on an element, the **cascade** decides which one wins:

1. **Importance** — `!important` declarations beat normal ones (avoid it except as a last resort).
2. **Specificity** — the more specific selector wins.
3. **Source order** — if specificity is equal, the rule that appears **later** wins.

**Specificity** is counted as three numbers (ids, classes/attributes/pseudo-classes, types/pseudo-elements):

| Selector | Specificity |
|----------|-------------|
| `p` | (0, 0, 1) |
| `.note` | (0, 1, 0) |
| `p.note` | (0, 1, 1) |
| `#intro` | (1, 0, 0) |
| `nav a:hover` | (0, 1, 2) |

Compare from the left: any id beats any number of classes.

```html
<style>
  #title { color: green; }
  .heading { color: red; }
  h1 { color: blue; }
</style>
<h1 id="title" class="heading">Which colour am I?</h1>
```

It is green: `#title` has the highest specificity, regardless of order.

```quiz id=css-sel-q1 type=single skill=css-cascade
? Which declaration wins for `<p class="intro">`?
~~~
p.intro { color: red; }
.intro { color: blue; }
~~~
+ red — `p.intro` (0,1,1) is more specific than `.intro` (0,1,0)
- blue — it comes later
> Source order only decides between equal specificities.
```

## Inheritance

Some properties — mostly text-related, like `color`, `font-family` and `line-height` — are **inherited** by descendants. Layout properties such as `padding`, `border` and `width` are not. That is why setting `font-family` once on `body` styles the whole page.

> [!TIP] Keep specificity low
> Style mostly with single classes (`.card`, `.card-title`). Low, flat specificity makes rules easy to override later; ids and long chains create "specificity wars".

```quiz id=css-sel-q2 type=single skill=css-cascade
? `ul > li` matches…
+ `<li>` elements that are direct children of a `<ul>`
- every `<li>` inside a `<ul>` at any depth
- the first `<li>` of each list
> `>` is the child combinator; a space means any descendant.
```

```quiz id=css-sel-q3 type=multiple skill=css-cascade
? Which properties are inherited by default? Select all that apply.
+ `color`
+ `font-family`
- `border`
- `margin`
> Text properties inherit; box properties don't.
```

```exercise
css-ex-specificity
```

> [!SUMMARY]
> - A rule = selector + declarations; prefer external stylesheets.
> - Selectors: type, class, id, attribute, combinators, pseudo-classes, pseudo-elements.
> - The cascade: importance → specificity (ids, classes, types) → source order.
> - Text properties inherit; box properties don't.
