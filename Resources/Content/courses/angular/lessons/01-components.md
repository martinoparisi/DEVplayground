## Angular in one picture

Angular is a complete framework from Google, written in TypeScript: components, a template language, dependency injection, a router, forms and an HTTP client all come in the box, with strong conventions. It is popular for large business applications where consistency matters.

A **component** is a TypeScript class plus a template. Modern Angular components are *standalone* and declare what they use:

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

## Template syntax

| Syntax | Meaning |
|--------|---------|
| `{{ expr }}` | interpolate a value as text |
| `[property]="expr"` | bind a DOM/component property (`[disabled]`, `[src]`, `[class.active]`) |
| `(event)="handler()"` | listen to an event (`(click)`, `(input)`, custom outputs) |
| `[(ngModel)]="value"` | two-way binding (forms) |
| `@if` / `@else`, `@for (…; track …)`, `@switch` | control flow blocks |
| `value \| pipe: arg` | transform for display: `date`, `currency`, `uppercase`, custom pipes |

Components communicate with **inputs** (data in, like props) and **outputs** (events out): `name = input.required<string>()` and `selected = output<number>()`.

## The logic is plain TypeScript

Behind the template, a component is a class whose methods you can run and test like any TypeScript code. Pipes, too, are classes with a `transform` method:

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
? Which template disables a button while `saving` is true?
+ `<button [disabled]="saving">Save</button>`
- `<button disabled="{{saving}}">Save</button>` is the only way
- `<button (disabled)="saving">Save</button>`
- `<button #disabled>Save</button>`
> Square brackets bind a property; parentheses listen to events.
```

```quiz id=ng-comp-q2 type=truefalse skill=ng-components
? In `@for (item of items; track item.id)`, the `track` expression helps Angular reuse DOM elements when the list changes.
= true
> Like React keys, tracking by a stable id avoids re-creating every row.
```

```exercise
ng-ex-pipe
```

> [!SUMMARY]
> - A component = class + template; standalone components list their `imports`.
> - `{{ }}` text, `[prop]` property binding, `(event)` listeners, `@if/@for` control flow, `|` pipes.
> - Component and pipe logic is ordinary TypeScript you can test directly.
