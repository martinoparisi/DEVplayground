## Funzioni che prendono e restituiscono funzioni

Una **funzione di ordine superiore** riceve una funzione, ne restituisce una, o entrambe le cose. Le usi già: `map`, `filter` e `reduce` accettano una callback.

```javascript
const orders = [
  { id: 1, total: 40, paid: true },
  { id: 2, total: 15, paid: false },
  { id: 3, total: 60, paid: true },
];

const paidTotal = orders
  .filter(o => o.paid)
  .map(o => o.total)
  .reduce((sum, t) => sum + t, 0);
console.log(paidTotal);
```

`reduce` riduce un array a un solo valore: la callback riceve l'**accumulatore** e l'elemento corrente e restituisce il nuovo accumulatore. Passa sempre il valore iniziale (qui `0`) — senza, un array vuoto lancia un errore.

```javascript
const words = ["apple", "avocado", "banana", "blueberry", "cherry"];
const byLetter = words.reduce((acc, w) => {
  (acc[w[0]] ??= []).push(w);
  return acc;
}, {});
console.log(byLetter);
```

## Comporre funzioni

Piccole funzioni con un solo scopo si possono concatenare in una pipeline. Un helper `pipe` prende delle funzioni e restituisce una nuova funzione che le applica da sinistra a destra:

```javascript
const pipe = (...fns) => input => fns.reduce((value, fn) => fn(value), input);

const trim = s => s.trim();
const lower = s => s.toLowerCase();
const slug = s => s.replace(/[^a-z0-9]+/g, "-");

const toSlug = pipe(trim, lower, slug);
console.log(toSlug("  Hello World, JS!  "));
```

## Funzioni che ricordano: memoizzazione

Una closure può tenere una cache privata. Una funzione **memoizzata** restituisce il risultato memorizzato quando viene richiamata con lo stesso argomento:

```javascript
function memoize(fn) {
  const cache = new Map();
  return arg => {
    if (!cache.has(arg)) cache.set(arg, fn(arg));
    return cache.get(arg);
  };
}

let computations = 0;
const square = memoize(n => { computations++; return n * n; });
console.log(square(9), square(9), square(4), computations);
```

Memoizza solo le funzioni **pure**: stesso input, stesso output, nessun effetto collaterale.

```quiz id=js2-fn-q1 type=predict skill=js2-functional
? Che cosa stampa?
~~~
const compose = (f, g) => x => f(g(x));
const inc = x => x + 1;
const double = x => x * 2;
console.log(compose(inc, double)(5), compose(double, inc)(5));
~~~
= 11 12
> `compose(f, g)` applica prima `g`: inc(double(5)) fa 11, double(inc(5)) fa 12.
```

## Aggiornamenti immutabili

Modificare dati condivisi provoca bug difficili da rintracciare (e rompe le librerie di UI come React che confrontano i riferimenti). Costruisci invece valori nuovi:

```javascript
const cart = { items: [{ id: 1, qty: 1 }], coupon: null };

const added = { ...cart, items: [...cart.items, { id: 2, qty: 3 }] };
const updated = { ...added, items: added.items.map(i => i.id === 1 ? { ...i, qty: i.qty + 1 } : i) };
const removed = { ...updated, items: updated.items.filter(i => i.id !== 2) };

console.log(JSON.stringify(cart.items), JSON.stringify(updated.items), JSON.stringify(removed.items));

const sorted = [3, 1, 2].toSorted();
console.log(sorted, Object.isFrozen(Object.freeze({ a: 1 })));
```

`toSorted`, `toReversed` e `with(index, value)` sono le versioni che non modificano di `sort`, `reverse` e dell'assegnazione per indice.

```quiz id=js2-fn-q2 type=single skill=js2-functional
? Quale chiamata **non** modifica l'array originale `a`?
- `a.sort()`
- `a.push(4)`
+ `a.toSorted()`
- `a.reverse()`
> `sort`, `push` e `reverse` modificano sul posto; `toSorted` restituisce un nuovo array ordinato.
```

```quiz id=js2-fn-q3 type=truefalse skill=js2-functional
? `[].reduce((a, b) => a + b)` restituisce 0.
= false
> Senza valore iniziale, ridurre un array vuoto lancia un TypeError. Passa il valore iniziale: `reduce(fn, 0)`.
```

```exercise
js2-ex-pipe
```

> [!SUMMARY]
> - `map` trasforma, `filter` seleziona, `reduce` riduce — dai sempre a `reduce` un valore iniziale.
> - `pipe(...fns)` compone piccole funzioni in una sola.
> - Le closure possono tenere una cache privata: memoizza le funzioni pure.
> - Aggiorna i dati in modo immutabile con spread, `map`, `filter`, `toSorted`.
