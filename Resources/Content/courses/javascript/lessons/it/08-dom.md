## Il Document Object Model

Quando un browser carica l'HTML, costruisce un albero di oggetti — il **DOM** — con un nodo per ogni elemento. JavaScript può leggere e modificare questo albero, e la pagina si aggiorna subito. Gli esempi di questa lezione sono documenti HTML con uno `<script>`; **Anteprima** li mostra dal vivo, e l'output di `console.log` compare sotto l'anteprima.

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

`querySelector` accetta un selettore CSS (`#id`, `.class`, `tag`) e restituisce il primo elemento corrispondente; `querySelectorAll` li restituisce tutti.

## Cambiare contenuti e classi

- `element.textContent = "..."` imposta il testo in sicurezza (l'HTML non viene interpretato).
- `element.classList.add/remove/toggle("name")` cambia le classi CSS.
- `element.setAttribute("href", "...")` imposta gli attributi.
- `document.createElement("li")` + `parent.append(child)` aggiungono nuovi elementi.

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

> [!WARNING] innerHTML e testo non affidabile
> `element.innerHTML = userInput` interpreta il testo come HTML, quindi un valore malevolo può iniettare script (XSS). Usa `textContent` per il testo che arriva dagli utenti o dalle API.

## Eventi

L'interattività nasce dagli **eventi**: clic, tasti premuti, invii di form. `addEventListener(type, handler)` esegue una funzione quando l'evento accade:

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

Fai clic sul pulsante nell'anteprima. Il gestore è una closure su `likes`.

## Form

I form vengono inviati ricaricando la pagina, a meno che tu non chiami `event.preventDefault()`:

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

`input.value` è sempre una stringa, proprio come l'`input()` di Python.

```quiz id=js-dom-q1 type=single skill=js-dom
? Quale elemento trova `document.querySelector(".card")`?
- Un elemento con id "card"
+ Il primo elemento con classe "card"
- Tutti gli elementi con classe "card"
- Un elemento `<card>`
> `.` seleziona per classe e `querySelector` restituisce solo la prima corrispondenza.
```

```quiz id=js-dom-q2 type=single skill=js-dom
? Perché chiamare `event.preventDefault()` in un gestore di submit?
+ Per impedire al browser di ricaricare la pagina con i dati del form
- Per fermare gli altri listener
- Per svuotare il form
> L'azione predefinita dell'invio di un form è la navigazione; impedirla lascia il controllo alla logica della tua pagina.
```

```quiz id=js-dom-q3 type=truefalse skill=js-dom
? Impostare `textContent` con un testo fornito dall'utente può iniettare HTML nella pagina.
= false
> `textContent` inserisce testo semplice; quello pericoloso è `innerHTML`.
```

```exercise
js-ex-dom-counter
```

> [!SUMMARY]
> - Il DOM è l'albero vivo degli elementi della pagina; seleziona con `querySelector(All)`.
> - Cambia i contenuti con `textContent`, le classi con `classList`, la struttura con `createElement`/`append`.
> - Reagisci alle azioni dell'utente con `addEventListener`; chiama `preventDefault()` sugli invii dei form.
> - Non mettere mai testo non affidabile in `innerHTML`.
