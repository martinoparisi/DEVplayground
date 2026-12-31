---
id: html-ex-profile-card
title: Profile card
kind: write
difficulty: beginner
runtime: web
lesson: html-links-media
skills: html-content
---
## Description
Build a small profile card inside the `<body>`:

- an image with `src="avatar.png"` and a **descriptive** `alt` text (at least 10 characters; the file doesn't exist, so you'll see the alt text in the preview);
- a heading `<h2>` with a name;
- a paragraph that contains at least one `<strong>` word;
- an email link (`href` starting with `mailto:`) whose text is **not** "click here";
- a link to `https://developer.mozilla.org` that opens in a new tab.

## Objective
Use links, images and meaningful text elements.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Profile</title>
</head>
<body>
  <!-- Your profile card here -->
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Profile</title>
</head>
<body>
  <img src="avatar.png" alt="Portrait of Ada smiling, wearing glasses" width="96" height="96">
  <h2>Ada Lovelace</h2>
  <p>I write <strong>analytical</strong> programs and notes about engines.</p>
  <p>
    <a href="mailto:ada@example.com">Email Ada</a> ·
    <a href="https://developer.mozilla.org" target="_blank">Read the MDN docs</a>
  </p>
</body>
</html>
```

## Explanation
`alt` describes the image for people who can't see it. Link text should describe the destination. `target="_blank"` opens a new tab.

## Hints
1. `<img src="avatar.png" alt="...">` — describe what the photo shows.
2. Email links use `href="mailto:address"`.
3. Add `target="_blank"` to the MDN link.

## Tests
```test name="Image with descriptive alt"
(() => { const img = document.querySelector('img[src="avatar.png"]'); return !!img && (img.getAttribute("alt") || "").trim().length >= 10; })()
```
```test name="Heading"
!!document.querySelector("h2") && document.querySelector("h2").textContent.trim().length > 0
```
```test name="Strong text in a paragraph"
!!document.querySelector("p strong")
```
```test name="Descriptive email link"
(() => { const a = document.querySelector('a[href^="mailto:"]'); return !!a && !/click here/i.test(a.textContent) && a.textContent.trim().length > 0; })()
```
```test name="MDN link in a new tab"
!!document.querySelector('a[href^="https://developer.mozilla.org"][target="_blank"]')
```
