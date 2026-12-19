## Map: un vero dizionario

Gli oggetti semplici vengono spesso usati come dizionari, ma le loro chiavi sono sempre stringhe ed ereditano proprietà come `toString`. Una `Map` accetta chiavi di qualsiasi tipo, ricorda l'ordine di inserimento e conosce la propria dimensione:

```javascript
const visits = new Map();
visits.set("/home", 3);
visits.set("/about", 1);
visits.set("/home", visits.get("/home") + 1);

console.log(visits.get("/home"), visits.has("/contact"), visits.size);
for (const [page, count] of visits) {
  console.log(page, count);
}
console.log([...visits.keys()], Object.fromEntries(visits));
```

Le chiavi possono essere anche oggetti — comodo per associare dati alle cose senza modificarle:

```javascript
const ada = { name: "Ada" };
const grace = { name: "Grace" };
const lastLogin = new Map([[ada, "2026-03-01"], [grace, "2026-03-04"]]);
console.log(lastLogin.get(grace));
```

## Raggruppare

`Map.groupBy` (e `Object.groupBy`) costruiscono gruppi a partire da un array usando una funzione chiave:

```javascript
const products = [
  { name: "Mug", category: "kitchen", price: 8 },
  { name: "Lamp", category: "home", price: 25 },
  { name: "Pan", category: "kitchen", price: 30 },
];
const byCategory = Object.groupBy(products, p => p.category);
console.log(Object.keys(byCategory), byCategory.kitchen.map(p => p.name));
```

## Set: valori unici

Un `Set` memorizza ogni valore una sola volta. È il modo più rapido per togliere i duplicati e verificare l'appartenenza:

```javascript
const tags = ["js", "web", "js", "css", "web"];
const unique = new Set(tags);
console.log(unique.size, unique.has("css"), [...unique]);

const a = new Set([1, 2, 3, 4]);
const b = new Set([3, 4, 5]);
console.log([...a].filter(x => b.has(x)), [...new Set([...a, ...b])]);
```

```quiz id=js2-coll-q1 type=predict skill=js2-collections
? Che cosa stampa?
~~~
const m = new Map([[1, "one"], ["1", "string one"]]);
console.log(m.size, m.get(1), m.get("1"));
~~~
= 2 one string one
> Una Map tiene il numero 1 e la stringa "1" come chiavi diverse — un oggetto semplice le trasformerebbe entrambe nella stringa "1".
```

## Il protocollo di iterazione

`for…of`, lo spread e la destrutturazione funzionano con qualsiasi **iterabile**: un oggetto con un metodo `[Symbol.iterator]` che restituisce un iteratore. Il modo più semplice per scriverne uno è un metodo generatore (`*`):

```javascript
class Range {
  constructor(start, end, step = 1) {
    Object.assign(this, { start, end, step });
  }
  *[Symbol.iterator]() {
    for (let n = this.start; n < this.end; n += this.step) yield n;
  }
}

const r = new Range(0, 10, 3);
console.log([...r]);
for (const n of new Range(1, 4)) console.log(n);
const [first, second] = r;
console.log(first + second);
```

I generatori sono pigri, quindi un iterabile può anche essere infinito, purché chi lo consuma si fermi.

```quiz id=js2-coll-q2 type=single skill=js2-collections
? Devi contare quante volte compare ogni parola, mantenendo l'ordine di prima apparizione. Qual è la scelta migliore?
- Un array di parole
- Un `Set`
+ Una `Map` da parola a conteggio
- Una `WeakMap`
> Una Map memorizza parola → conteggio, mantiene l'ordine di inserimento e ha `size`. Un Set registra solo la presenza.
```

```quiz id=js2-coll-q3 type=truefalse skill=js2-collections
? `[...new Set(array)]` restituisce i valori dell'array senza duplicati, nell'ordine di prima apparizione.
= true
> Un Set tiene la prima occorrenza di ogni valore, in ordine di inserimento, e lo spread lo ritrasforma in un array.
```

```exercise
js2-ex-inventory
```

> [!SUMMARY]
> - `Map`: chiavi di qualsiasi tipo, ordinata, `size`, `get/set/has/delete`; `Object.fromEntries(map)` la converte in oggetto.
> - `Object.groupBy` / `Map.groupBy` raggruppano gli elementi di un array per chiave.
> - `Set` toglie i duplicati e risponde rapidamente a `has`.
> - Implementa `*[Symbol.iterator]()` per far funzionare i tuoi oggetti con `for…of` e lo spread.
