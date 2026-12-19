## Where JavaScript runs

JavaScript was created in 1995 to make web pages interactive, and every browser includes a JavaScript engine. Since 2009, **Node.js** lets the same language run outside the browser — for servers, command-line tools and build systems. In this course, plain examples run with Node.js; examples that touch a web page run in a live preview.

```javascript
console.log("Hello from JavaScript!");
console.log("2 + 3 =", 2 + 3);
```

`console.log` prints its arguments separated by spaces — JavaScript's equivalent of Python's `print`. In a browser its output goes to the developer console; here it goes to the console below the editor.

## Statements, semicolons and blocks

A JavaScript program is a sequence of **statements**, usually ending with a semicolon. JavaScript can insert missing semicolons automatically, but relying on that occasionally produces surprises, so most style guides write them. Blocks are grouped with **curly braces** instead of indentation:

```javascript
const temperature = 31;
if (temperature > 30) {
  console.log("Hot day");
  console.log("Drink water");
}
console.log("Done");
```

Indentation is still important for humans, but the braces define the structure.

## Comments

```javascript
// A single-line comment.
/*
   A comment spanning
   several lines.
*/
console.log("Comments are ignored");
```

```quiz id=js-intro-q1 type=predict skill=js-basics
? What does this print?
~~~
console.log("4" + 2);
console.log(4 + 2);
~~~
= 42
= 6
> With a string on either side, `+` concatenates: `"4" + 2` → `"42"`. Two numbers are added.
```

## Errors

Like Python, JavaScript stops with an error message that names the problem and the line:

```javascript error
console.log("before");
consol.log("typo");
```

`ReferenceError: consol is not defined` — the engine does not know the name `consol`. Notice that `before` is printed first: this error happens at runtime, when the line is reached.

> [!NOTE] Browser vs Node
> The language is the same, but the available APIs differ. Browsers provide `document`, `window` and `fetch`; Node provides `process`, `fs` (files) and `require`/`import` of modules. Code using `document` fails in Node with `ReferenceError: document is not defined`.

```quiz id=js-intro-q2 type=single skill=js-basics
? What defines a block in JavaScript?
- Indentation
+ Curly braces `{ }`
- The keyword `end`
- Blank lines
> Braces delimit blocks. Indentation is a readability convention only.
```

```quiz id=js-intro-q3 type=truefalse skill=js-basics
? Code that uses `document.querySelector` can run unchanged in Node.js.
= false
> `document` is a browser API. Node.js has no web page and no DOM.
```

```exercise
js-ex-hello
```

> [!SUMMARY]
> - JavaScript runs in browsers and, through Node.js, everywhere else.
> - `console.log` prints; statements end with `;`; braces delimit blocks.
> - `//` and `/* */` are comments.
> - Browser APIs (`document`) and Node APIs (`fs`) are different.
