## Collecting input

Forms let users enter data: sign-ups, searches, settings. A `<form>` groups controls and sends their values somewhere when submitted.

```html
<form action="/subscribe" method="post">
  <label for="email">Email</label>
  <input id="email" name="email" type="email" required autocomplete="email">

  <label for="plan">Plan</label>
  <select id="plan" name="plan">
    <option value="free">Free</option>
    <option value="pro">Pro</option>
  </select>

  <button type="submit">Subscribe</button>
</form>
```

- `name` is the key under which the value is sent.
- `action` is where the data goes; `method` is usually `get` (search, visible in the URL) or `post` (changes, private data).
- A `<button>` inside a form submits it by default.

## Labels are not optional

Every control needs a **label**. Clicking the label focuses the field (a bigger target), and screen readers announce it. Connect them with `for`/`id`, or wrap:

```html
<label for="name">Full name</label>
<input id="name" name="name">

<label><input type="checkbox" name="terms" required> I accept the terms</label>
```

> [!MISTAKE] Placeholder as label
> `placeholder` text disappears when typing starts and is often low-contrast. Use it for examples ("e.g. ada@example.com"), never instead of a `<label>`.

## Input types help users

The right `type` gives the correct mobile keyboard, a date picker, and built-in validation:

| Type | Use |
|------|-----|
| `email` | Email addresses — validates the format |
| `password` | Hidden characters |
| `number` | Numbers, with `min`, `max`, `step` |
| `tel` | Phone numbers (numeric keypad) |
| `date`, `time` | Native pickers |
| `checkbox` | Independent yes/no options |
| `radio` | One choice from a group (same `name`) |
| `search`, `url`, `color`, `range` | Specialised inputs |

```html
<form>
  <fieldset>
    <legend>Experience</legend>
    <label><input type="radio" name="level" value="new" checked> New to coding</label>
    <label><input type="radio" name="level" value="some"> Some experience</label>
  </fieldset>
  <label for="age">Age</label>
  <input id="age" name="age" type="number" min="10" max="120">
  <label for="bio">Short bio</label>
  <textarea id="bio" name="bio" rows="3" maxlength="200"></textarea>
  <button>Save</button>
</form>
```

`<fieldset>` and `<legend>` group related controls — essential for radio groups so the question is announced with each option.

## Built-in validation

Attributes such as `required`, `minlength`, `maxlength`, `min`, `max` and `pattern` make the browser block submission and explain the problem. Try submitting this empty:

```html
<form>
  <label for="user">Username (3–12 letters)</label>
  <input id="user" name="user" required pattern="[A-Za-z]{3,12}">
  <button>Create</button>
</form>
```

> [!WARNING] Validate on the server too
> Browser validation helps users, but anyone can bypass it. A server must always validate and sanitise the data it receives.

```quiz id=html-form-q1 type=single skill=html-forms
? Why give two radio buttons the same `name`?
+ So that selecting one deselects the other — they form one group
- So that both are sent to the server
- It is required for styling
> Radios sharing a name are mutually exclusive.
```

```quiz id=html-form-q2 type=multiple skill=html-forms
? What does a properly associated `<label>` provide? Select all that apply.
+ A larger click target that focuses the input
+ A name for the field announced by screen readers
- Server-side validation
> Labels are about usability and accessibility; validation is a separate concern.
```

```quiz id=html-form-q3 type=fill skill=html-forms
? Which input `type` validates email addresses and shows an email keyboard on phones? `<input type="_____">`
= email
> `type="email"`.
```

```exercise
html-ex-signup-form
```

> [!SUMMARY]
> - Forms group controls; `name` identifies each value; buttons submit.
> - Every control needs a `<label>`; group radios with `<fieldset>`/`<legend>`.
> - Choose specific input types and validation attributes — and always validate on the server as well.
