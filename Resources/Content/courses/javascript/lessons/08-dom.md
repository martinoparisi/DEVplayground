## The Document Object Model

When a browser loads HTML, it builds a tree of objects — the **DOM** — one node per element. JavaScript can read and change this tree, and the page updates immediately. Examples in this lesson are HTML documents with a `<script>`; **Preview** renders them live, and `console.log` output appears below the preview.

```html
<!doctype html>
<h1 id="title">Hello</h1>
<p class="note">This text will change.</p>
<script>
  const title = document.querySelector("#title");
  title.textContent = "Hello from JavaScript";
  const note = document.querySelector(".note");
  note.style.color = "teal";
  console.log("Found", document.querySelectorAll("p").length, "paragraph(s)");
</script>
```

`querySelector` takes a CSS selector (`#id`, `.class`, `tag`) and returns the first matching element; `querySelectorAll` returns all of them.

## Changing content and classes

- `element.textContent = "..."` sets text safely (HTML is not interpreted).
- `element.classList.add/remove/toggle("name")` changes CSS classes.
- `element.setAttribute("href", "...")` sets attributes.
- `document.createElement("li")` + `parent.append(child)` add new elements.

```html
<!doctype html>
<style>.done { text-decoration: line-through; color: gray; }</style>
<ul id="list"></ul>
<script>
  const list = document.querySelector("#list");
  for (const task of ["Read lesson", "Do exercise", "Review"]) {
    const li = document.createElement("li");
    li.textContent = task;
    list.append(li);
  }
  list.firstElementChild.classList.add("done");
</script>
```

> [!WARNING] innerHTML and untrusted text
> `element.innerHTML = userInput` interprets the text as HTML, so a malicious value can inject scripts (XSS). Use `textContent` for text coming from users or APIs.

## Events

Interactivity comes from **events**: clicks, key presses, form submissions. `addEventListener(type, handler)` runs a function when the event happens:

```html
<!doctype html>
<button id="like">Like</button>
<span id="count">0</span>
<script>
  let likes = 0;
  const button = document.querySelector("#like");
  const count = document.querySelector("#count");
  button.addEventListener("click", () => {
    likes += 1;
    count.textContent = likes;
    console.log("likes:", likes);
  });
</script>
```

Click the button in the preview. The handler is a closure over `likes`.

## Forms

Forms submit by reloading the page unless you call `event.preventDefault()`:

```html
<!doctype html>
<form id="f">
  <label>Name <input id="name" required></label>
  <button>Greet</button>
</form>
<p id="out"></p>
<script>
  document.querySelector("#f").addEventListener("submit", (event) => {
    event.preventDefault();
    const name = document.querySelector("#name").value.trim();
    document.querySelector("#out").textContent = `Hello, ${name}!`;
  });
</script>
```

`input.value` is always a string, just like Python's `input()`.

```quiz id=js-dom-q1 type=single skill=js-dom
? Which selector does `document.querySelector(".card")` match?
- An element with id "card"
+ The first element with class "card"
- All elements with class "card"
- A `<card>` element
> `.` selects by class and `querySelector` returns only the first match.
```

```quiz id=js-dom-q2 type=single skill=js-dom
? Why call `event.preventDefault()` in a submit handler?
+ To stop the browser from reloading the page with the form data
- To stop other listeners
- To clear the form
> The default action of submitting a form is navigation; preventing it keeps your single-page logic in control.
```

```quiz id=js-dom-q3 type=truefalse skill=js-dom
? Setting `textContent` with user-provided text can inject HTML into the page.
= false
> `textContent` inserts plain text; `innerHTML` is the dangerous one.
```

```exercise
js-ex-dom-counter
```

> [!SUMMARY]
> - The DOM is the live tree of page elements; select with `querySelector(All)`.
> - Change content with `textContent`, classes with `classList`, structure with `createElement`/`append`.
> - React to user actions with `addEventListener`; call `preventDefault()` on form submits.
> - Never put untrusted text into `innerHTML`.
