## Text with meaning

Choose elements by **meaning**, not appearance:

```html
<p>Paragraphs hold blocks of text.</p>
<p><strong>Strong</strong> marks importance; <em>em</em> marks emphasis.</p>
<p>Use <code>console.log()</code> for code and <kbd>⌘</kbd> + <kbd>R</kbd> for keys.</p>
<blockquote cite="https://example.com">A quotation from another source.</blockquote>
<p>Line one<br>Line two in the same paragraph (an address, a poem).</p>
```

`<b>` and `<i>` exist too, but they only change style; `<strong>` and `<em>` carry meaning that screen readers can convey.

## Links

The `<a>` (anchor) element with an `href` creates a link:

```html
<p>
  <a href="https://www.w3.org/">Absolute URL</a> ·
  <a href="about.html">Relative: a file next to this page</a> ·
  <a href="#contact">Jump to a section</a> ·
  <a href="mailto:hello@example.com">Email</a>
</p>
<h2 id="contact">Contact</h2>
```

- **Absolute** URLs include the scheme and host (`https://…`).
- **Relative** URLs are resolved from the current page's location (`images/logo.png`, `../index.html`).
- `#id` links to the element with that `id` on the page.

Link text should make sense out of context. "Click here" is meaningless in a screen reader's list of links; "Download the 2026 timetable (PDF)" is not.

> [!NOTE] Opening a new tab
> `target="_blank"` opens a new tab. Use it sparingly — users can always choose to open links in new tabs themselves.

```quiz id=html-link-q1 type=single skill=html-content
? A page at `/docs/guide.html` links to `img/a.png`. Which file does the browser request?
- `/img/a.png`
+ `/docs/img/a.png`
- `/docs/guide.html/img/a.png`
> Relative URLs resolve from the folder containing the current page.
```

## Images

`<img>` is a void element with two essential attributes:

```html
<img src="https://upload.wikimedia.org/wikipedia/commons/thumb/c/c3/Python-logo-notext.svg/120px-Python-logo-notext.svg.png"
     alt="Python logo: two interlocking snakes, blue and yellow"
     width="120" height="120">
```

- `src` is the image URL.
- `alt` is the **alternative text** read by screen readers and shown if the image fails to load. Describe the image's purpose. Purely decorative images get an empty `alt=""` so they are skipped.
- `width` and `height` let the browser reserve space before the image loads, preventing the layout from jumping.

(This preview needs internet access to load the remote image; notice how the `alt` text takes its place when it can't.)

## Figures

`<figure>` groups an image (or code, a chart…) with its caption:

```html
<figure>
  <img src="chart.png" alt="Bar chart: study minutes rising from 10 to 45 over a week">
  <figcaption>Study time in the first week.</figcaption>
</figure>
```

```quiz id=html-link-q2 type=single skill=html-content
? Best `alt` text for a photo of the product being sold?
- `alt="image"`
- `alt="photo.jpg"`
+ `alt="Red waterproof hiking jacket with hood, front view"`
- No `alt` attribute
> Describe what a sighted user would learn from the image. File names and "image" add nothing.
```

```quiz id=html-link-q3 type=multiple skill=html-content
? Which elements convey meaning (semantics) rather than just style? Select all that apply.
+ `<strong>`
+ `<em>`
- `<b>`
+ `<code>`
> `<b>` only makes text bold. The others tell assistive technology what the text *is*.
```

```exercise
html-ex-profile-card
```

> [!SUMMARY]
> - Pick text elements by meaning: `p`, `strong`, `em`, `code`, `blockquote`.
> - `<a href>` links absolute, relative or in-page (`#id`) targets; write descriptive link text.
> - `<img>` needs `src` and meaningful `alt`; add `width`/`height`.
> - `<figure>` + `<figcaption>` caption media.
