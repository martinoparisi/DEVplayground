## Ambito di blocco

Le variabili dichiarate con `let` e `const` esistono solo dentro il blocco `{ }` in cui sono dichiarate:

```javascript
const message = "outer";
if (true) {
  const message = "inner";
  const onlyHere = 1;
  console.log(message);
}
console.log(message);
console.log(typeof onlyHere);
```

Dentro il blocco, il `message` interno **oscura** quello esterno; fuori, quello esterno torna visibile. `onlyHere` non esiste fuori dal suo blocco, quindi `typeof` riporta `undefined`.

## Le funzioni vedono verso l'esterno, non verso l'interno

Una funzione può leggere le variabili degli ambiti che la circondano. Il codice esterno non vede le variabili dichiarate dentro la funzione:

```javascript
const taxRate = 0.22;

function gross(net) {
  const total = net * (1 + taxRate);
  return Math.round(total * 100) / 100;
}

console.log(gross(100));
console.log(typeof total);
```

## Closure

Ecco l'idea chiave: una funzione mantiene l'accesso alle variabili dell'ambito in cui è stata **creata**, anche dopo che quell'ambito ha finito di eseguire. La funzione più quelle variabili ricordate è una **closure**.

```javascript
function makeCounter() {
  let count = 0;
  return () => {
    count += 1;
    return count;
  };
}

const counterA = makeCounter();
const counterB = makeCounter();
console.log(counterA(), counterA(), counterA());
console.log(counterB());
```

Ogni chiamata a `makeCounter` crea un nuovo `count`. La arrow function restituita si chiude su *quel* `count`. `counterA` e `counterB` hanno conteggi indipendenti, e nessun codice esterno può modificarli direttamente: le closure ti danno uno **stato privato**.

```quiz id=js-scope-q1 type=predict skill=js-scope
? Che cosa stampa?
~~~
function multiplier(factor) {
  return n => n * factor;
}
const triple = multiplier(3);
const half = multiplier(0.5);
console.log(triple(10), half(10), triple(half(4)));
~~~
= 30 5 6
> Ogni funzione restituita ricorda il proprio `factor`. half(4) = 2, triple(2) = 6.
```

## Una trappola classica: var nei cicli

Con `var` tutte le iterazioni condividono una sola variabile; con `let` ogni iterazione ha la sua. Le closure create nel ciclo rivelano la differenza:

```javascript
const withVar = [];
for (var i = 0; i < 3; i++) withVar.push(() => i);
const withLet = [];
for (let j = 0; j < 3; j++) withLet.push(() => j);
console.log(withVar.map((f) => f()), withLet.map((f) => f()));
```

`var` stampa `[3, 3, 3]` perché tutte e tre le closure vedono lo stesso `i`, che è finito a 3. `let` stampa `[0, 1, 2]`. Un motivo in più per non usare mai `var`.

```quiz id=js-scope-q2 type=single skill=js-scope
? Perché il codice fuori da `makeCounter` non può impostare `count` a 100?
- `count` è una costante
+ `count` vive nell'ambito di `makeCounter`; solo la closure può raggiungerlo
- JavaScript vieta di cambiare i numeri
> La variabile non sta in nessun ambito visibile dall'esterno; la closure è l'unico modo per arrivarci.
```

```quiz id=js-scope-q3 type=truefalse skill=js-scope
? Due contatori creati da chiamate separate a `makeCounter()` condividono lo stesso `count`.
= false
> Ogni chiamata crea un nuovo ambito con il suo `count`.
```

```exercise
js-ex-counter
```

> [!SUMMARY]
> - `let`/`const` hanno ambito di blocco; le dichiarazioni interne possono oscurare quelle esterne.
> - Le funzioni possono leggere le variabili esterne, non il contrario.
> - Una closure è una funzione più le variabili catturate al momento della creazione — utile per lo stato privato.
> - Preferisci `let` nei cicli; `var` condivide una sola variabile tra le iterazioni.
