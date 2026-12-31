## Angular in un'immagine

Angular è un framework completo di Google, scritto in TypeScript: componenti, un linguaggio di template, dependency injection, un router, form e un client HTTP sono tutti inclusi, con convenzioni forti. È diffuso per le grandi applicazioni aziendali, dove conta la coerenza.

Un **componente** è una classe TypeScript più un template. I componenti Angular moderni sono *standalone* e dichiarano ciò che usano:

```ts norun
import { Component, signal } from "@angular/core";
import { CurrencyPipe } from "@angular/common";

@Component({
  selector: "app-product-card",
  imports: [CurrencyPipe],
  template: `
    <article [class.sold-out]="stock() === 0">
      <h2>{{ name }}</h2>
      <p>{{ price | currency: "EUR" }}</p>
      @if (stock() > 0) {
        <button (click)="buy()">Buy ({{ stock() }} left)</button>
      } @else {
        <p>Sold out</p>
      }
      <ul>
        @for (tag of tags; track tag) { <li>{{ tag }}</li> } @empty { <li>No tags</li> }
      </ul>
    </article>
  `,
})
export class ProductCardComponent {
  name = "Mug";
  price = 8.5;
  tags = ["kitchen", "gift"];
  stock = signal(2);

  buy() {
    this.stock.update(s => s - 1);
  }
}
```

## La sintassi dei template

| Sintassi | Significato |
|--------|---------|
| `{{ expr }}` | interpola un valore come testo |
| `[property]="expr"` | lega una proprietà del DOM/del componente (`[disabled]`, `[src]`, `[class.active]`) |
| `(event)="handler()"` | ascolta un evento (`(click)`, `(input)`, output personalizzati) |
| `[(ngModel)]="value"` | binding bidirezionale (form) |
| `@if` / `@else`, `@for (…; track …)`, `@switch` | blocchi di controllo del flusso |
| `value \| pipe: arg` | trasforma per la visualizzazione: `date`, `currency`, `uppercase`, pipe personalizzate |

I componenti comunicano con gli **input** (dati in ingresso, come le props) e gli **output** (eventi in uscita): `name = input.required<string>()` e `selected = output<number>()`.

## La logica è TypeScript semplice

Dietro il template, un componente è una classe i cui metodi puoi eseguire e testare come qualsiasi codice TypeScript. Anche le pipe sono classi con un metodo `transform`:

```typescript
class TruncatePipe {
  transform(value: string, limit = 20, suffix = "…"): string {
    return value.length <= limit ? value : value.slice(0, limit - suffix.length).trimEnd() + suffix;
  }
}

class ProductCard {
  name = "Ergonomic mechanical keyboard with backlight";
  stock = 2;
  buy(): string {
    if (this.stock === 0) return "sold out";
    this.stock -= 1;
    return `bought, ${this.stock} left`;
  }
}

const pipe = new TruncatePipe();
const card = new ProductCard();
console.log(pipe.transform(card.name));
console.log(card.buy(), "|", card.buy(), "|", card.buy());
```

```quiz id=ng-comp-q1 type=single skill=ng-components
? Quale template disabilita un pulsante mentre `saving` è true?
+ `<button [disabled]="saving">Save</button>`
- `<button disabled="{{saving}}">Save</button>` è l'unico modo
- `<button (disabled)="saving">Save</button>`
- `<button #disabled>Save</button>`
> Le parentesi quadre legano una proprietà; le parentesi tonde ascoltano gli eventi.
```

```quiz id=ng-comp-q2 type=truefalse skill=ng-components
? In `@for (item of items; track item.id)`, l'espressione `track` aiuta Angular a riusare gli elementi del DOM quando la lista cambia.
= true
> Come le key di React, tracciare tramite un id stabile evita di ricreare ogni riga.
```

```exercise
ng-ex-pipe
```

> [!SUMMARY]
> - Un componente = classe + template; i componenti standalone elencano i loro `imports`.
> - `{{ }}` testo, `[prop]` binding di proprietà, `(event)` ascoltatori, `@if/@for` controllo del flusso, `|` pipe.
> - La logica di componenti e pipe è normale TypeScript che puoi testare direttamente.
