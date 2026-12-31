---
id: html-ex-skeleton
title: A proper document
kind: fix
difficulty: beginner
runtime: web
lesson: html-structure
skills: html-structure
---
## Description
The page below shows text, but it is not a proper HTML5 document. Rewrite it so that it has:

- the HTML5 doctype and an `<html>` element with `lang="en"`;
- a `<head>` with `<meta charset="utf-8">`, the viewport meta tag and the title **Study plan**;
- a `<body>` with exactly one `<h1>` reading **Study plan**, followed by the two paragraphs.

## Objective
Write the standard HTML5 skeleton.

## Starter
```html file=index.html
Study plan
<p>Monday: HTML structure.</p>
<p>Tuesday: links and images.</p>
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Study plan</title>
</head>
<body>
  <h1>Study plan</h1>
  <p>Monday: HTML structure.</p>
  <p>Tuesday: links and images.</p>
</body>
</html>
```

## Explanation
The doctype enables standards mode, `lang` helps assistive technology, the head carries metadata, and the visible heading becomes a real `<h1>` instead of loose text.

## Hints
1. Start with `<!doctype html>` and wrap everything in `<html lang="en">`.
2. Metadata (charset, viewport, title) goes in `<head>`; visible content goes in `<body>`.
3. Turn the loose "Study plan" text into `<h1>Study plan</h1>`.

## Tests
```test name="Language is English"
document.documentElement.lang === "en"
```
```test name="Title"
document.title === "Study plan"
```
```test name="Charset and viewport meta"
!!document.querySelector('head meta[charset]') && !!document.querySelector('head meta[name="viewport"]')
```
```test name="One h1 with the page title"
document.querySelectorAll("h1").length === 1 && document.querySelector("h1").textContent.trim() === "Study plan"
```
```test name="Paragraphs kept"
document.querySelectorAll("body > p").length === 2
```

## Checks
- require `(?i)<!doctype html>` Start the file with the HTML5 doctype.
