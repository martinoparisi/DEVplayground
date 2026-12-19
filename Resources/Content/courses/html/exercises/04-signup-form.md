---
id: html-ex-signup-form
title: Sign-up form
kind: write
difficulty: intermediate
runtime: web
lesson: html-forms
skills: html-forms
---
## Description
Create a sign-up `<form>` with:

- an **email** field (`type="email"`, `name="email"`, required);
- a **password** field (`type="password"`, `name="password"`, required, at least 8 characters via `minlength`);
- a **checkbox** `name="terms"` that must be checked (required);
- a submit button.

Every input must have an associated `<label>`.

## Objective
Build an accessible form with built-in validation.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Sign up</title></head>
<body>
  <h1>Create an account</h1>
  <form>
    <input placeholder="Email">
    <input placeholder="Password">
    <button>Sign up</button>
  </form>
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Sign up</title></head>
<body>
  <h1>Create an account</h1>
  <form>
    <label for="email">Email</label>
    <input id="email" name="email" type="email" required autocomplete="email">

    <label for="password">Password (at least 8 characters)</label>
    <input id="password" name="password" type="password" required minlength="8" autocomplete="new-password">

    <label><input type="checkbox" name="terms" required> I accept the terms</label>

    <button type="submit">Sign up</button>
  </form>
</body>
</html>
```

## Explanation
Specific input types and validation attributes let the browser help the user; labels make each field understandable and clickable.

## Hints
1. Give each input an `id` and a `<label for="...">` with the same value (or wrap the checkbox in its label).
2. Use `type="email"`, `type="password"` and `type="checkbox"`, each with a `name`.
3. Add `required` to all three and `minlength="8"` to the password.

## Tests
```test name="Email field"
(() => { const i = document.querySelector('form input[name="email"]'); return !!i && i.type === "email" && i.required; })()
```
```test name="Password field"
(() => { const i = document.querySelector('form input[name="password"]'); return !!i && i.type === "password" && i.required && i.minLength >= 8; })()
```
```test name="Terms checkbox"
(() => { const i = document.querySelector('form input[name="terms"]'); return !!i && i.type === "checkbox" && i.required; })()
```
```test name="Every input is labelled"
Array.from(document.querySelectorAll("form input")).every(i => i.labels && i.labels.length > 0 && i.labels[0].textContent.trim().length > 0)
```
```test name="Invalid when empty"
document.querySelector("form").checkValidity() === false
```
```test name="Submit button"
!!document.querySelector('form button:not([type="button"]), form input[type="submit"]')
```
