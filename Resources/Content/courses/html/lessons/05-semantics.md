## Semantic HTML

A page made only of `<div>`s can look right, but it says nothing about what each part *is*. Semantic elements describe their role:

```html
<header>
  <a href="/">Dev Blog</a>
  <nav aria-label="Main">
    <ul>
      <li><a href="/articles">Articles</a></li>
      <li><a href="/about">About</a></li>
    </ul>
  </nav>
</header>
<main>
  <article>
    <h1>Why semantics matter</h1>
    <p>Published <time datetime="2026-11-22">22 November 2026</time></p>
    <section>
      <h2>Screen readers</h2>
      <p>Landmarks let users jump straight to the content.</p>
    </section>
  </article>
  <aside>
    <h2>Related</h2>
    <p>Accessibility basics.</p>
  </aside>
</main>
<footer>© 2026 Dev Blog</footer>
```

| Element | Meaning |
|---------|---------|
| `<header>` | Introductory content or site banner |
| `<nav>` | A major block of navigation links |
| `<main>` | The main content — exactly one per page |
| `<article>` | Self-contained content (post, card, comment) |
| `<section>` | A thematic group, normally with a heading |
| `<aside>` | Tangential content (sidebar, related links) |
| `<footer>` | Footer for the page or a section |

Use `<div>` (and `<span>` for inline text) only when no semantic element fits — typically as a styling hook.

## Why it matters

- **Accessibility**: screen readers list landmarks (`main`, `nav`…) and headings so users can jump around instead of listening to everything.
- **Keyboard support**: real `<button>`s are focusable and respond to Enter/Space; a clickable `<div>` does neither without extra work.
- **SEO**: search engines understand which part is the main article.
- **Maintainability**: `<nav>` is self-explanatory; `<div class="x7">` is not.

```quiz id=html-sem-q1 type=single skill=html-semantics
? A clickable "Save" control should be…
+ A `<button>`
- A `<div>` with a click handler
- A `<span>` styled as a button
- An `<a>` without `href`
> Buttons are focusable, keyboard-operable and announced as buttons — for free.
```

## Accessibility basics

- Every image has appropriate `alt` text.
- Every form control has a label.
- Headings form a logical outline.
- Text has sufficient colour contrast (a CSS concern).
- Everything works with the keyboard alone.
- ARIA attributes (`aria-label`, `aria-expanded`…) fill gaps **only** when no native element exists. The first rule of ARIA: prefer native HTML.

## Metadata in the head

```html
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Learn SQL joins — Dev Blog</title>
  <meta name="description" content="A visual explanation of INNER and LEFT JOIN with runnable examples.">
  <link rel="canonical" href="https://example.com/sql-joins">
  <link rel="icon" href="/favicon.svg">
  <meta property="og:title" content="Learn SQL joins">
</head>
```

- `<title>` and `description` are what search results usually show — write them for humans.
- `canonical` tells search engines the preferred URL for duplicate pages.
- Open Graph (`og:`) tags control link previews in chats and social networks.

```quiz id=html-sem-q2 type=multiple skill=html-semantics
? Which help search engines understand a page? Select all that apply.
+ A descriptive `<title>`
+ A `<meta name="description">`
+ A logical heading hierarchy
- Using many `<div>` elements
> Clear titles, descriptions and structure help both search engines and people.
```

```quiz id=html-sem-q3 type=truefalse skill=html-semantics
? A page should contain exactly one `<main>` element.
= true
> `<main>` marks the dominant content; screen readers offer "skip to main content" based on it.
```

```exercise
html-ex-semantic-page
```

> [!SUMMARY]
> - Use landmarks: `header`, `nav`, `main`, `article`, `section`, `aside`, `footer`.
> - Native elements (buttons, labels, headings) give accessibility for free; ARIA is a last resort.
> - Write a meaningful `title` and `description`; add canonical and social metadata when publishing.
