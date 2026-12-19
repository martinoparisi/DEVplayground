## Errori che significano qualcosa

`throw new Error("...")` funziona, ma chi chiama può esaminare solo il messaggio — fragile. Estendi `Error` per dare a ogni tipo di fallimento il proprio tipo e dati aggiuntivi:

```javascript
class ValidationError extends Error {
  constructor(field, message) {
    super(`${field}: ${message}`);
    this.name = "ValidationError";
    this.field = field;
  }
}

class NotFoundError extends Error {
  name = "NotFoundError";
}

function findUser(id) {
  if (!Number.isInteger(id)) throw new ValidationError("id", "must be an integer");
  throw new NotFoundError(`no user ${id}`);
}

for (const id of ["7", 7]) {
  try {
    findUser(id);
  } catch (err) {
    if (err instanceof ValidationError) console.log("bad input on", err.field, "-", err.message);
    else if (err instanceof NotFoundError) console.log(err.name, err.message);
    else throw err;
  }
}
```

L'`else throw err` rilancia ciò che non sai gestire — non inghiottire mai gli errori inattesi.

## Conservare la causa

Quando un fallimento di basso livello diventa uno di livello più alto, passa l'originale come `cause`. I log mostrano così tutta la storia:

```javascript
function loadSettings(text) {
  try {
    return JSON.parse(text);
  } catch (err) {
    throw new Error("settings file is corrupted", { cause: err });
  }
}

try {
  loadSettings("{ theme: dark }");
} catch (err) {
  console.log(err.message, "| cause:", err.cause.name);
}
```

## finally

`finally` viene eseguito sia che il `try` sia riuscito, sia che abbia lanciato un errore o restituito un valore — il posto per la pulizia:

```javascript
function withLock(fn) {
  console.log("lock");
  try {
    return fn();
  } finally {
    console.log("unlock");
  }
}

console.log(withLock(() => "result"));
try {
  withLock(() => { throw new Error("boom"); });
} catch (err) {
  console.log("caught", err.message);
}
```

```quiz id=js2-err-q1 type=predict skill=js2-errors
? Che cosa stampa?
~~~
function f() {
  try {
    return "try";
  } finally {
    console.log("finally");
  }
}
console.log(f());
~~~
= finally
= try
> `finally` viene eseguito prima che la funzione restituisca davvero, quindi il suo log compare per primo; il valore restituito resta "try".
```

## Testare con node:assert

Node include un modulo di asserzioni. Ogni asserzione lancia un `AssertionError` con un messaggio chiaro quando fallisce — un'infrastruttura di test minuscola ma vera:

```javascript
const assert = require("node:assert/strict");

function slugify(title) {
  return title.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
}

const cases = [
  ["Hello World", "hello-world"],
  ["  Trim me  ", "trim-me"],
  ["C++ & Rust!", "c-rust"],
];
for (const [input, expected] of cases) {
  assert.equal(slugify(input), expected);
}
assert.deepEqual(cases.map(([i]) => slugify(i)).length, 3);
assert.throws(() => slugify(null), TypeError);
console.log("all", cases.length + 1, "checks passed");

try {
  assert.equal(slugify("A B"), "a_b");
} catch (err) {
  console.log(err.name, "-", err.code);
}
```

`deepEqual` confronta la struttura invece dell'identità; `throws` verifica che una funzione lanci un errore (eventualmente di una classe specifica). Per suite più grandi, `node:test` aggiunge funzioni di test, raggruppamenti e un runner.

```quiz id=js2-err-q2 type=single skill=js2-errors
? Come dovrebbe riconoscere un `ValidationError` chi chiama?
- `err.message.includes("Validation")`
+ `err instanceof ValidationError`
- `typeof err === "ValidationError"`
- `err == ValidationError`
> `instanceof` verifica la classe (e le sottoclassi) e non si rompe quando cambiano i messaggi.
```

```quiz id=js2-err-q3 type=truefalse skill=js2-errors
? `assert.equal({a: 1}, {a: 1})` passa con `node:assert/strict`.
= false
> `equal` confronta con `===`, e due oggetti diversi non sono mai identici. Usa `assert.deepEqual` per confrontare la struttura.
```

```exercise
js2-ex-order
```

> [!SUMMARY]
> - Estendi `Error` (imposta `name`, aggiungi campi) e verifica con `instanceof`; rilancia ciò che non sai gestire.
> - `new Error(message, { cause })` conserva il fallimento originale.
> - `finally` viene sempre eseguito — usalo per la pulizia.
> - `node:assert/strict`: `equal`, `deepEqual`, `throws` fanno test rapidi e veri.
