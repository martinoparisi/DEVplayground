## What HTML is

HTML (HyperText Markup Language) describes the **structure and meaning** of a web page: this is a heading, this is a paragraph, this is a link. It is not a programming language — it has no variables or loops — but every web page, app and email template is built on it. How things *look* is CSS's job; how they *behave* is JavaScript's.

## Elements, tags and attributes

An **element** usually consists of an opening tag, content and a closing tag:

```html
<p>This is a <strong>paragraph</strong> with an <a href="https://developer.mozilla.org">important link</a>.</p>
```

- `<p>` … `</p>` are the **tags**; together with the content they form the element.
- `href="…"` is an **attribute**: extra information written inside the opening tag as `name="value"`.
- Elements **nest**: the `<strong>` and `<a>` are inside the `<p>`. They must close in reverse order of opening.

Some elements are **void** — they have no content and no closing tag, such as `<img>`, `<br>` and `<input>`.

## The document skeleton

Every HTML5 page starts the same way. Press **Preview** and edit the text:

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

| Part | Purpose |
|------|---------|
| `<!doctype html>` | Tells the browser to use modern standards mode |
| `<html lang="en">` | Root element; `lang` helps screen readers and translation |
| `<head>` | Information *about* the page: title, character set, styles |
| `<meta charset="utf-8">` | Correct display of accents and symbols |
| `<meta name="viewport">` | Makes the page scale properly on phones |
| `<title>` | Text in the browser tab, bookmarks and search results |
| `<body>` | Everything the user sees |

```quiz id=html-str-q1 type=single skill=html-structure
? Where does the `<title>` element belong?
+ Inside `<head>`
- Inside `<body>`, before `<h1>`
- Before `<!doctype html>`
- Anywhere
> `<head>` holds metadata such as the title; it is shown in the tab, not on the page.
```

## Headings

`<h1>` to `<h6>` create a hierarchy like a book's chapters and sections. Use one `<h1>` for the page's main topic and don't skip levels for styling reasons — screen-reader users navigate by headings, and search engines use them to understand the page.

```html
<h1>Pasta recipes</h1>
<h2>Carbonara</h2>
<h3>Ingredients</h3>
<h3>Method</h3>
<h2>Cacio e pepe</h2>
```

> [!MISTAKE] Choosing headings by size
> Picking `<h4>` because it "looks smaller" breaks the outline. Choose the level by structure; change the size with CSS.

## Whitespace and comments

Browsers collapse runs of spaces and line breaks into a single space, so formatting your HTML with indentation does not affect the page. Comments look like `<!-- this -->` and are not displayed.

```html
<p>These     words
   are on     one line.</p>
<!-- This comment is invisible -->
```

```quiz id=html-str-q2 type=multiple skill=html-structure
? Which statements are true? Select all that apply.
+ `<img>` is a void element with no closing tag
+ Attributes are written in the opening tag
- Extra spaces in the HTML source appear on the page
- HTML decides colours and fonts
> Whitespace collapses; presentation belongs to CSS.
```

```quiz id=html-str-q3 type=single skill=html-structure
? A page about bicycles has an `<h1>`. A section about brakes should use…
+ `<h2>`
- `<h4>`, because it is smaller
- Another `<h1>`
> Sub-sections of the main topic are the next level down.
```

```exercise
html-ex-skeleton
```

> [!SUMMARY]
> - Elements = tags + content; attributes add information; elements nest.
> - Every page: doctype, `html` with `lang`, `head` (charset, viewport, title), `body`.
> - Use headings as a hierarchy, one `<h1>` per page.
