## Stato reattivo con i signal

Un **signal** è un valore che avvisa chi lo legge quando cambia. Angular usa i signal per sapere esattamente quali parti di un template devono aggiornarsi — senza confrontare l'intero componente.

```ts norun
import { signal, computed, effect } from "@angular/core";

const quantity = signal(1);                         // writable
const unitPrice = signal(8.5);
const total = computed(() => quantity() * unitPrice());   // derived, read-only, cached

effect(() => console.log(`Total is now ${total()}`)); // re-runs when total changes

quantity.set(3);
quantity.update(q => q + 1);
```

- Leggi un signal **chiamandolo**: `quantity()`.
- Scrivi con `set(value)` o `update(fn)`.
- `computed` viene rivalutato in modo pigro solo quando una dipendenza è cambiata; `effect` esegue effetti collaterali (log, salvataggio nello storage).

## Come funziona dentro

L'idea è abbastanza piccola da poterla implementare da solo. Quando un `computed` (o un effect) viene eseguito, registra ogni signal che legge; quando uno di quei signal cambia, viene segnato come superato. Questa versione eseguibile segue la stessa API:

```typescript
type Reader = { markDirty(): void };
let active: Reader | null = null;

function signal<T>(initial: T) {
  let value = initial;
  const readers = new Set<Reader>();
  const read = () => { if (active) readers.add(active); return value; };
  read.set = (next: T) => { if (next !== value) { value = next; [...readers].forEach(r => r.markDirty()); } };
  read.update = (fn: (v: T) => T) => read.set(fn(value));
  return read;
}

function computed<T>(fn: () => T) {
  let cached: T, dirty = true;
  const readers = new Set<Reader>();
  const self: Reader = { markDirty() { if (!dirty) { dirty = true; [...readers].forEach(r => r.markDirty()); } } };
  return () => {
    if (active) readers.add(active);
    if (dirty) { const previous = active; active = self; cached = fn(); active = previous; dirty = false; }
    return cached;
  };
}

const quantity = signal(1);
const price = signal(8.5);
let evaluations = 0;
const total = computed(() => { evaluations++; return quantity() * price(); });

console.log(total(), total(), "evaluations:", evaluations);   // cached: evaluated once
quantity.set(3);
console.log(total(), "evaluations:", evaluations);
quantity.set(3);                                                 // same value: nothing changes
console.log(total(), "evaluations:", evaluations);
```

L'implementazione reale di Angular aggiunge la pianificazione degli effect, le funzioni di uguaglianza e l'integrazione con la change detection — ma il tracciamento delle dipendenze è esattamente questo.

## I signal nei componenti

Lo stato dei componenti diventa signal, i valori derivati diventano `computed`, e il template li legge chiamandoli: `{{ total() }}`. Anche gli input sono signal (`input()`), quindi i valori derivati si aggiornano automaticamente quando il genitore passa nuovi dati.

```quiz id=ng-sig-q1 type=predict skill=ng-signals lang=typescript
? Che cosa stampa? (Usa la stessa idea della piccola implementazione dei signal: un contatore delle valutazioni.)
~~~
let runs = 0;
let value = 2;
let cache: number | null = null;
const double = () => { if (cache === null) { runs++; cache = value * 2; } return cache; };
double(); double();
value = 5; cache = null;
console.log(double(), runs);
~~~
= 10 2
> Il valore derivato resta in cache finché il suo input non cambia e la cache non viene invalidata — la stessa idea di computed().
```

```quiz id=ng-sig-q2 type=multiple skill=ng-signals
? Quali affermazioni sui signal di Angular sono vere?
+ Leggi un signal chiamandolo, per esempio `count()`
+ I valori `computed` sono di sola lettura
- `effect` è il posto giusto per ricavare i valori mostrati nel template
+ `update(fn)` imposta un nuovo valore calcolato da quello attuale
> I valori derivati vanno in computed; gli effect servono per gli effetti collaterali.
```

```exercise
ng-ex-cart-signals
```

> [!SUMMARY]
> - `signal` contiene lo stato (`()` per leggere, `set`/`update` per scrivere).
> - `computed` ricava valori in cache e di sola lettura; `effect` esegue effetti collaterali.
> - Il tracciamento delle dipendenze registra quali signal legge ogni calcolo.
