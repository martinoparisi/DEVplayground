## Routes

The router maps URL paths to components. Routes are plain data:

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

Templates link with `<a routerLink="/products/7">` and render the active route in `<router-outlet />`. A component reads its parameters with `inject(ActivatedRoute)` or, more simply, as an input when `withComponentInputBinding()` is enabled.

## Reactive forms

Reactive forms describe fields and **validators** in code. A validator is just a function that receives a control and returns `null` (valid) or an errors object:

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

In Angular the same functions plug into `new FormControl("", [Validators.required, Validators.email])`, and the template shows messages with `@if (form.controls.email.hasError("email")) { … }`.

## HTTP and creating a project

`HttpClient` returns **Observables** (RxJS streams) that you subscribe to or convert to signals with `toSignal`. Creating, serving and building an app uses the CLI, which needs Node.js and npm in your terminal:

```bash norun
npm install -g @angular/cli
ng new shop --style=css --ssr=false
cd shop
ng serve                      # http://localhost:4200 with live reload
ng generate component product-card
ng build                      # optimized bundle in dist/
```

```quiz id=ng-routing-q1 type=single skill=ng-routing
? Which route matches `/products/42` and exposes `42` as a parameter?
+ `{ path: "products/:id", component: ProductDetailComponent }`
- `{ path: "products/42", component: ProductDetailComponent }` only
- `{ path: "**", component: ProductDetailComponent }` only
- `{ path: "products", children: [] }`
> `:id` declares a parameter segment.
```

```quiz id=ng-routing-q2 type=single skill=ng-routing
? What does a validator return when the value is valid?
+ `null`
- `true`
- an empty string
- the value itself
> Validators return null for valid values and an errors object otherwise.
```

```exercise
ng-ex-validators
```

> [!SUMMARY]
> - Routes are data: paths, parameters (`:id`), guards, lazy loading, wildcard.
> - Validators are pure functions returning `null` or an errors object.
> - `ng new`, `ng serve`, `ng generate`, `ng build` drive real projects.
