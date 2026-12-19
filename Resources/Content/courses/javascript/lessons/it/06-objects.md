## Oggetti letterali

Gli oggetti raggruppano valori con un nome (**proprietà**):

```javascript
const book = {
  title: "Dune",
  author: "Frank Herbert",
  year: 1965,
  tags: ["sci-fi", "classic"],
};
console.log(book.title, book["year"]);
book.rating = 5;
delete book.year;
console.log(Object.keys(book));
```

La notazione con il punto (`book.title`) è la norma; le parentesi quadre servono quando la chiave è in una variabile o non è un identificatore valido (`book[key]`, `obj["first-name"]`).

## Forma abbreviata, destrutturazione e spread

```javascript
const name = "Ada";
const age = 36;
const user = { name, age, role: "admin" };   // shorthand for name: name

const { role, ...personal } = user;           // destructuring with rest
console.log(role, personal);

const updated = { ...user, age: 37 };          // copy with a change
console.log(user.age, updated.age);
```

Lo spread crea una **copia superficiale**: le proprietà di primo livello vengono copiate, ma gli oggetti annidati restano condivisi.

## Iterare sugli oggetti

```javascript
const stock = { apples: 3, pears: 0, plums: 12 };
for (const [fruit, count] of Object.entries(stock)) {
  console.log(`${fruit}: ${count}`);
}
const total = Object.values(stock).reduce((a, b) => a + b, 0);
console.log("total", total);
```

## Optional chaining e nullish coalescing

Accedere a una proprietà di `undefined` solleva un errore. `?.` invece si ferma prima, e `??` fornisce un ripiego solo per `null`/`undefined`:

```javascript
const profile = { name: "Ada", address: null, score: 0 };
console.log(profile.address?.city);
console.log(profile.address?.city ?? "unknown city");
console.log(profile.score ?? 10, profile.score || 10);
```

Nota la differenza nell'ultima riga: `||` considera falsy lo `0` e lo sostituisce, `??` lo mantiene.

```quiz id=js-obj-q1 type=predict skill=js-objects
? Che cosa stampa?
~~~
const base = { a: 1, b: 2 };
const copy = { ...base, b: 3, c: 4 };
const { a, ...others } = copy;
console.log(a, Object.keys(others).join(""), base.b);
~~~
= 1 bc 2
> La copia con spread sovrascrive `b` e aggiunge `c` senza toccare `base`. La destrutturazione estrae `a`, lasciando `b` e `c`.
```

## JSON

JSON (JavaScript Object Notation) è il formato testuale delle API web. Somiglia agli oggetti letterali, ma le chiavi vanno tra virgolette doppie e le funzioni non sono ammesse:

```javascript
const order = { id: 42, items: ["tea", "cake"], paid: false };
const text = JSON.stringify(order);
console.log(text);
const back = JSON.parse(text);
console.log(back.items.length, typeof text, typeof back);
```

## Classi

Le classi creano tanti oggetti con la stessa forma e lo stesso comportamento:

```javascript
class Account {
  #balance = 0;              // private field

  constructor(owner) {
    this.owner = owner;
  }

  deposit(amount) {
    if (amount <= 0) throw new Error("amount must be positive");
    this.#balance += amount;
    return this;
  }

  get balance() {
    return this.#balance;
  }
}

const acct = new Account("Ada").deposit(50).deposit(25);
console.log(acct.owner, acct.balance);
```

`this` si riferisce all'oggetto su cui è stato chiamato il metodo. I campi che iniziano con `#` sono davvero privati: il codice fuori dalla classe non può leggerli. `get balance()` definisce una proprietà in sola lettura.

```quiz id=js-obj-q2 type=single skill=js-objects
? `const s = { score: 0 }`. Quanto vale `s.score || 100`?
- `0`
+ `100`
> `||` ripiega su qualsiasi valore falsy, compreso 0. Usa `s.score ?? 100` per mantenere lo 0.
```

```quiz id=js-obj-q3 type=multiple skill=js-objects
? Quali sono JSON valido? Seleziona tutte le risposte corrette.
+ `{"name": "Ada", "age": 36}`
- `{name: "Ada"}`
- `{"greet": function () {}}`
+ `[1, 2, {"ok": true}]`
> JSON richiede chiavi tra virgolette doppie e ammette solo stringhe, numeri, booleani, null, array e oggetti.
```

```exercise
js-ex-inventory
```

> [!SUMMARY]
> - Gli oggetti contengono proprietà con nome; accedi con il punto o le parentesi quadre.
> - Lo spread copia (in superficie) e unisce; la destrutturazione spacchetta.
> - `?.` e `??` gestiscono in sicurezza i valori mancanti.
> - `JSON.stringify`/`JSON.parse` convertono da e verso il testo.
> - Le classi uniscono stato e metodi; i `#campi` sono privati.
