## Un thread, molti compiti

JavaScript esegue il tuo codice su **un solo thread**. Può comunque aspettare timer, rete e file senza bloccarsi perché l'attesa avviene fuori dal tuo codice: quando qualcosa termina, una callback viene messa in una **coda**, e l'**event loop** la esegue appena lo stack delle chiamate è vuoto.

Le code che contano sono due:

- la **coda dei task** (macrotask): timer (`setTimeout`), I/O, eventi;
- la **coda dei microtask**: le reazioni delle promise (`.then`, il codice dopo `await`) e `queueMicrotask`.

Dopo ogni task, il motore esegue **tutti** i microtask in attesa prima di prendere il task successivo.

```javascript
console.log("1: script start");

setTimeout(() => console.log("5: timeout"), 0);

Promise.resolve().then(() => console.log("3: promise"));
queueMicrotask(() => console.log("4: microtask"));

console.log("2: script end");
```

Il codice sincrono finisce per primo (1, 2); poi i microtask (3, 4) nell'ordine in cui sono stati accodati; solo allora il timer (5), anche con un ritardo di 0.

```quiz id=js2-loop-q1 type=predict skill=js2-event-loop
? Che cosa stampa?
~~~
setTimeout(() => console.log("A"), 0);
Promise.resolve().then(() => console.log("B"));
console.log("C");
~~~
= C
= B
= A
> Prima il codice sincrono, poi i microtask (la promise), poi i task (il timer).
```

## await e la coda dei microtask

`await` mette in pausa la funzione async e programma il resto come microtask. Il codice dopo la chiamata intanto continua a essere eseguito:

```javascript
async function load() {
  console.log("load: before await");
  await null;
  console.log("load: after await");
}

console.log("start");
load();
console.log("end");
```

La funzione viene eseguita in modo sincrono fino al suo primo `await`; il resto viene eseguito dopo il codice sincrono corrente.

## Bloccare il loop

Poiché il thread è uno solo, un lungo calcolo sincrono blocca tutto il resto — i timer scattano in ritardo, un server smette di rispondere, una pagina non risponde più:

```javascript
const start = Date.now();
setTimeout(() => console.log(`timer fired after ${Date.now() - start >= 200 ? "at least 200" : "less than 200"} ms`), 10);

while (Date.now() - start < 200) {
  // busy-wait: nothing else can run
}
console.log("busy loop done");
```

Il timer aveva chiesto 10 ms ma ha dovuto aspettare che il ciclo finisse.

## Dalle callback alle promise

I timer usano le callback. Avvolgerli in una promise permette di usare `await`:

```javascript
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

async function countdown() {
  for (let i = 3; i > 0; i--) {
    console.log(i);
    await sleep(20);
  }
  console.log("go!");
}
countdown();
```

```quiz id=js2-loop-q2 type=predict skill=js2-event-loop
? Che cosa stampa?
~~~
async function f() {
  console.log(1);
  await Promise.resolve();
  console.log(3);
}
f();
console.log(2);
~~~
= 1
= 2
= 3
> `f` viene eseguita in modo sincrono fino ad `await`, quindi 1 viene stampato per primo; il resto di `f` è un microtask che viene eseguito dopo il `console.log(2)` sincrono.
```

```quiz id=js2-loop-q3 type=truefalse skill=js2-event-loop
? `setTimeout(fn, 0)` esegue `fn` prima delle callback delle promise già in coda.
= false
> I microtask già in coda (le callback delle promise) vengono sempre eseguiti prima del task successivo, e la callback di un timer è un task.
```

```exercise
js2-ex-timeout
```

> [!SUMMARY]
> - Un solo thread: il codice sincrono viene eseguito fino in fondo, poi i microtask, poi il task successivo.
> - Le callback delle promise e il codice dopo `await` sono microtask; timer e I/O sono task.
> - Un lungo lavoro sincrono blocca timer ed eventi.
> - `new Promise(resolve => setTimeout(resolve, ms))` trasforma un timer in qualcosa su cui fare await.
