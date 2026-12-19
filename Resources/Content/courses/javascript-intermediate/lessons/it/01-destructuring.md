## Destrutturare gli oggetti

La destrutturazione estrae valori da oggetti e array in variabili con una sola istruzione. Per gli oggetti, i nomi delle variabili corrispondono ai nomi delle proprietà:

```javascript
const user = { name: "Ada", role: "engineer", languages: ["JS", "Python"] };

const { name, role } = user;
console.log(name, role);

const { name: fullName, country = "unknown" } = user;
console.log(fullName, country);
```

`name: fullName` **rinomina** durante l'estrazione; `country = "unknown"` è un **default** usato quando la proprietà è `undefined`.

La destrutturazione funziona direttamente nei parametri delle funzioni — un modo comune di accettare un «oggetto di opzioni»:

```javascript
function connect({ host = "localhost", port = 5432, ssl = false } = {}) {
  return `${ssl ? "postgres+ssl" : "postgres"}://${host}:${port}`;
}

console.log(connect({ host: "db.example.com", ssl: true }));
console.log(connect());
```

Il `= {}` finale permette a chi chiama di omettere del tutto l'argomento.

## Destrutturare gli array

La destrutturazione degli array è posizionale. Salta elementi lasciando posti vuoti e raccogli il resto con `...`:

```javascript
const scores = [92, 88, 75, 60];
const [first, second, ...others] = scores;
console.log(first, second, others);

const [, , third] = scores;
console.log(third);

let a = 1, b = 2;
[a, b] = [b, a];
console.log(a, b);
```

```quiz id=js2-destr-q1 type=predict skill=js2-syntax
? Che cosa stampa?
~~~
const { x = 10, y = 20, ...rest } = { x: 1, z: 3, w: 4 };
console.log(x, y, rest);
~~~
= 1 20 { z: 3, w: 4 }
> `x` esiste, quindi il suo default viene ignorato; `y` manca, quindi prende 20; le proprietà rimanenti finiscono in `rest`.
```

## Spread: copiare e unire

La sintassi spread `...` espande sul posto un array o un oggetto. È il modo idiomatico per fare **copie superficiali** e unire oggetti — vincono le proprietà che vengono dopo:

```javascript
const defaults = { theme: "light", fontSize: 14, autosave: true };
const userSettings = { theme: "dark" };
const settings = { ...defaults, ...userSettings };
console.log(settings);

const original = [3, 1, 2];
const sorted = [...original].sort();
console.log(original, sorted, Math.max(...original));
```

> [!WARNING] Le copie con spread sono superficiali
> `{ ...obj }` copia solo il primo livello. Gli oggetti annidati sono condivisi tra la copia e l'originale. Usa `structuredClone(obj)` per una copia profonda.

## Optional chaining e nullish coalescing

Leggere dati profondi che potrebbero mancare richiedeva catene di `&&`. `?.` si ferma su `null` o `undefined` e restituisce `undefined` invece di lanciare un errore; `??` fornisce un'alternativa **solo** per `null` o `undefined`:

```javascript
const order = { customer: { name: "Grace" }, discount: 0 };

console.log(order.customer?.address?.city);
console.log(order.customer?.address?.city ?? "no city");
console.log(order.discount || 10, order.discount ?? 10);
console.log(order.notify?.());
```

`order.discount || 10` dà 10 perché 0 è falsy; `??` mantiene lo 0 legittimo. `?.()` chiama una funzione solo se esiste.

```quiz id=js2-destr-q2 type=predict skill=js2-syntax
? Che cosa stampa?
~~~
const cfg = { retries: 0, timeout: null };
console.log(cfg.retries ?? 3, cfg.timeout ?? 1000, cfg.retries || 3);
~~~
= 0 1000 3
> `??` ripiega solo per `null`/`undefined` (timeout), mentre `||` sostituisce anche lo 0 falsy.
```

```quiz id=js2-destr-q3 type=truefalse skill=js2-syntax
? Dopo `const copy = { ...original }`, cambiare `copy.nested.value` lascia invariato `original.nested.value`.
= false
> Lo spread è una copia superficiale: `copy.nested` e `original.nested` sono lo stesso oggetto.
```

```exercise
js2-ex-config
```

> [!SUMMARY]
> - `const { a, b: renamed, c = 1, ...rest } = obj` e `const [x, , z, ...others] = arr`.
> - `{ ...a, ...b }` unisce gli oggetti (vince l'ultimo); `[...arr]` copia un array — entrambe copie superficiali.
> - `?.` legge in sicurezza attraverso valori mancanti; `??` ripiega solo per `null`/`undefined`.
