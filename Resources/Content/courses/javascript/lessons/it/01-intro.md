## Dove gira JavaScript

JavaScript è nato nel 1995 per rendere interattive le pagine web, e ogni browser include un motore JavaScript. Dal 2009, **Node.js** permette allo stesso linguaggio di girare fuori dal browser — per server, strumenti da riga di comando e sistemi di build. In questo corso gli esempi semplici girano con Node.js; quelli che toccano una pagina web girano in un'anteprima dal vivo.

```javascript
console.log("Hello from JavaScript!");
console.log("2 + 3 =", 2 + 3);
```

`console.log` stampa i suoi argomenti separati da spazi — l'equivalente JavaScript della `print` di Python. In un browser il suo output va nella console per sviluppatori; qui va nella console sotto l'editor.

## Istruzioni, punti e virgola e blocchi

Un programma JavaScript è una sequenza di **istruzioni**, di solito terminate da un punto e virgola. JavaScript può inserire da solo i punti e virgola mancanti, ma affidarsi a questo ogni tanto produce sorprese, quindi la maggior parte delle guide di stile li scrive. I blocchi si raggruppano con le **parentesi graffe** invece che con l'indentazione:

```javascript
const temperature = 31;
if (temperature > 30) {
  console.log("Hot day");
  console.log("Drink water");
}
console.log("Done");
```

L'indentazione resta importante per le persone, ma sono le graffe a definire la struttura.

## Commenti

```javascript
// A single-line comment.
/*
   A comment spanning
   several lines.
*/
console.log("Comments are ignored");
```

```quiz id=js-intro-q1 type=predict skill=js-basics
? Che cosa stampa?
~~~
console.log("4" + 2);
console.log(4 + 2);
~~~
= 42
= 6
> Con una stringa da una delle due parti, `+` concatena: `"4" + 2` → `"42"`. Due numeri vengono sommati.
```

## Errori

Come Python, JavaScript si ferma con un messaggio di errore che indica il problema e la riga:

```javascript error
console.log("before");
consol.log("typo");
```

`ReferenceError: consol is not defined` — il motore non conosce il nome `consol`. Nota che `before` viene stampato prima: questo errore avviene a runtime, quando si arriva a quella riga.

> [!NOTE] Browser contro Node
> Il linguaggio è lo stesso, ma le API disponibili cambiano. I browser forniscono `document`, `window` e `fetch`; Node fornisce `process`, `fs` (file) e `require`/`import` dei moduli. Il codice che usa `document` in Node fallisce con `ReferenceError: document is not defined`.

```quiz id=js-intro-q2 type=single skill=js-basics
? Che cosa definisce un blocco in JavaScript?
- L'indentazione
+ Le parentesi graffe `{ }`
- La parola chiave `end`
- Le righe vuote
> Le graffe delimitano i blocchi. L'indentazione è solo una convenzione per la leggibilità.
```

```quiz id=js-intro-q3 type=truefalse skill=js-basics
? Il codice che usa `document.querySelector` può girare in Node.js senza modifiche.
= false
> `document` è un'API del browser. Node.js non ha una pagina web né un DOM.
```

```exercise
js-ex-hello
```

> [!SUMMARY]
> - JavaScript gira nei browser e, grazie a Node.js, ovunque altrove.
> - `console.log` stampa; le istruzioni terminano con `;`; le graffe delimitano i blocchi.
> - `//` e `/* */` sono commenti.
> - Le API del browser (`document`) e quelle di Node (`fs`) sono diverse.
