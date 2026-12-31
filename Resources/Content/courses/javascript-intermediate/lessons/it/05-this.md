## this dipende dalla chiamata

In una funzione normale, `this` non viene fissato quando la funzione viene scritta: viene deciso **ogni volta che la funzione viene chiamata**, in base a come viene chiamata.

```javascript
"use strict";
const ada = {
  name: "Ada",
  hello() {
    return `Hi, I'm ${this?.name}`;
  },
};

console.log(ada.hello());

const grace = { name: "Grace", hello: ada.hello };
console.log(grace.hello());

const loose = ada.hello;
console.log(loose());
```

Chiamata come `obj.method()`, `this` è `obj`. Chiamata come funzione semplice, `this` è `undefined` (in modalità strict, che moduli e classi usano sempre). La stessa funzione dà tre risultati diversi.

## Il bug del metodo perso

Passare un metodo come callback lo stacca dal suo oggetto — una fonte classica di `Cannot read properties of undefined`:

```javascript
class Timer {
  constructor() {
    this.ticks = 0;
  }
  tick() {
    this.ticks++;
  }
}

const timer = new Timer();
const callbacks = [() => timer.tick(), timer.tick.bind(timer)];
callbacks.forEach(fn => fn());
console.log(timer.ticks);

try {
  [1].forEach(timer.tick);
} catch (err) {
  console.log(err.constructor.name);
}
```

Due soluzioni: avvolgere la chiamata in una arrow function, oppure creare una copia **legata** con `bind(obj)`, il cui `this` è permanentemente `obj`.

## Le arrow function ereditano this

Le arrow function non hanno un `this` proprio: usano il `this` del punto in cui sono scritte. Questo le rende perfette per le callback dentro i metodi — e sbagliate come metodi degli oggetti:

```javascript
class Basket {
  constructor() {
    this.items = [];
  }
  addAll(names) {
    names.forEach(name => this.items.push(name));
    return this.items.length;
  }
}
console.log(new Basket().addAll(["tea", "cake"]));

const obj = {
  value: 42,
  arrow: () => typeof this,
  regular() { return this.value; },
};
console.log(obj.arrow(), obj.regular());
```

## call e apply

`fn.call(obj, a, b)` invoca una funzione con un `this` esplicito; `apply` fa lo stesso con un array di argomenti:

```javascript
function introduce(greeting, punctuation) {
  return `${greeting}, I'm ${this.name}${punctuation}`;
}
console.log(introduce.call({ name: "Linus" }, "Hello", "!"));
console.log(introduce.apply({ name: "Margaret" }, ["Hi", "."]));
```

```quiz id=js2-this-q1 type=predict skill=js2-this
? Che cosa stampa?
~~~
const counter = {
  count: 10,
  regular() { return this.count; },
  later() { return [1].map(() => this.count); },
};
const { regular } = counter;
console.log(counter.later(), typeof regular.call(counter), counter.regular());
~~~
= [ 10 ] number 10
> La arrow function dentro `later` usa il `this` di `later` (il contatore). `call(counter)` fornisce `this` in modo esplicito, e `counter.regular()` è una normale chiamata di metodo.
```

```quiz id=js2-this-q2 type=single skill=js2-this
? `button.addEventListener("click", this.save)` dentro una classe perde `this`. Quale soluzione funziona?
- `addEventListener("click", this.save())`
+ `addEventListener("click", () => this.save())`
- `addEventListener("click", save)`
- `addEventListener("click", this.save.call)`
> La arrow function mantiene il `this` della classe e chiama `save` come metodo quando avviene il clic. `this.save()` lo chiamerebbe subito.
```

```quiz id=js2-this-q3 type=truefalse skill=js2-this
? Le arrow function sono una buona scelta per i metodi degli oggetti che leggono `this`.
= false
> Le arrow function prendono `this` dall'ambito circostante, non dall'oggetto a cui sono attaccate. Per i metodi usa la sintassi dei metodi.
```

```exercise
js2-ex-emitter
```

> [!SUMMARY]
> - Nelle funzioni normali, `this` viene impostato dalla chiamata: `obj.f()` → `obj`; `f()` → `undefined` (strict).
> - I metodi staccati perdono `this`: avvolgili in una arrow oppure usa `bind`.
> - Le arrow function ereditano `this` dal punto in cui sono scritte.
> - `call`/`apply` invocano una funzione con un `this` esplicito.
