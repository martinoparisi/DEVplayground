## Route

Il router associa i percorsi degli URL ai componenti. Le route sono semplici dati:

```ts norun
import { Routes } from "@angular/router";

export const routes: Routes = [
  { path: "", component: HomeComponent },
  { path: "products", component: ProductListComponent },
  { path: "products/:id", component: ProductDetailComponent },        // :id is a route parameter
  { path: "admin", canActivate: [authGuard], loadComponent: () => import("./admin.component") },  // lazy + guarded
  { path: "**", component: NotFoundComponent },                        // wildcard last
];
```

I template creano link con `<a routerLink="/products/7">` e mostrano la route attiva in `<router-outlet />`. Un componente legge i suoi parametri con `inject(ActivatedRoute)` o, più semplicemente, come input quando è attivo `withComponentInputBinding()`.

## Form reattivi

I form reattivi descrivono campi e **validatori** nel codice. Un validatore è solo una funzione che riceve un controllo e restituisce `null` (valido) o un oggetto di errori:

```typescript
type Control = { value: unknown };
type ValidationErrors = Record<string, unknown> | null;
type ValidatorFn = (control: Control) => ValidationErrors;

const required: ValidatorFn = c => (c.value === null || c.value === undefined || String(c.value).trim() === "" ? { required: true } : null);
const minLength = (min: number): ValidatorFn => c => {
  const length = String(c.value ?? "").length;
  return length < min ? { minlength: { requiredLength: min, actualLength: length } } : null;
};
const email: ValidatorFn = c => (/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(String(c.value ?? "")) ? null : { email: true });

function validate(value: unknown, validators: ValidatorFn[]): ValidationErrors {
  const errors = validators.map(v => v({ value })).filter(e => e !== null);
  return errors.length ? Object.assign({}, ...errors) : null;
}

console.log(JSON.stringify(validate("", [required, email])));
console.log(JSON.stringify(validate("ada", [required, minLength(5)])));
console.log(JSON.stringify(validate("ada@example.com", [required, email])));
```

In Angular le stesse funzioni si collegano a `new FormControl("", [Validators.required, Validators.email])`, e il template mostra i messaggi con `@if (form.controls.email.hasError("email")) { … }`.

## HTTP e creare un progetto

`HttpClient` restituisce degli **Observable** (stream di RxJS) a cui ti sottoscrivi o che converti in signal con `toSignal`. Creare, servire e compilare un'app usa la CLI, che richiede Node.js e npm nel tuo terminale:

```bash norun
npm install -g @angular/cli
ng new shop --style=css --ssr=false
cd shop
ng serve                      # http://localhost:4200 with live reload
ng generate component product-card
ng build                      # optimized bundle in dist/
```

```quiz id=ng-routing-q1 type=single skill=ng-routing
? Quale route corrisponde a `/products/42` ed espone `42` come parametro?
+ `{ path: "products/:id", component: ProductDetailComponent }`
- Solo `{ path: "products/42", component: ProductDetailComponent }`
- Solo `{ path: "**", component: ProductDetailComponent }`
- `{ path: "products", children: [] }`
> `:id` dichiara un segmento parametro.
```

```quiz id=ng-routing-q2 type=single skill=ng-routing
? Che cosa restituisce un validatore quando il valore è valido?
+ `null`
- `true`
- una stringa vuota
- il valore stesso
> I validatori restituiscono null per i valori validi e un oggetto di errori altrimenti.
```

```exercise
ng-ex-validators
```

> [!SUMMARY]
> - Le route sono dati: percorsi, parametri (`:id`), guard, caricamento lazy, wildcard.
> - I validatori sono funzioni pure che restituiscono `null` o un oggetto di errori.
> - `ng new`, `ng serve`, `ng generate`, `ng build` gestiscono i progetti reali.
