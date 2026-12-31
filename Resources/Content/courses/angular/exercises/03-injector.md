---
id: ng-ex-injector
title: Build an injector
kind: write
difficulty: advanced
runtime: typescript
lesson: ng-di
skills: ng-di
---
## Description
Implement `Injector.get(token)`:

- providers are `{ provide, useClass?, useValue?, deps? }`;
- `useValue` returns that value; otherwise construct `useClass` (or the token itself) passing the resolved `deps` in order;
- each token is created **once** per injector (singletons);
- a missing provider throws `Error("No provider for <Name>")`;
- a dependency cycle throws `Error("Circular dependency: A -> B -> A")` (names of the tokens in resolution order).

## Objective
Understand how DI resolves dependency graphs.

## Starter
```typescript
// deno-lint-ignore no-explicit-any
type Token = new (...args: any[]) => unknown;
type Provider = { provide: Token; useClass?: Token; useValue?: unknown; deps?: Token[] };

class Injector {
  constructor(private providers: Provider[]) {}

  get<T>(token: new (...args: never[]) => T): T {
    return new (token as new () => T)();
  }
}
```

## Solution
```typescript
// deno-lint-ignore no-explicit-any
type Token = new (...args: any[]) => unknown;
type Provider = { provide: Token; useClass?: Token; useValue?: unknown; deps?: Token[] };

class Injector {
  private instances = new Map<Token, unknown>();
  private resolving: Token[] = [];

  constructor(private providers: Provider[]) {}

  get<T>(token: new (...args: never[]) => T): T {
    const key = token as Token;
    if (this.instances.has(key)) return this.instances.get(key) as T;
    if (this.resolving.includes(key)) {
      const path = [...this.resolving.slice(this.resolving.indexOf(key)), key].map(t => t.name).join(" -> ");
      throw new Error(`Circular dependency: ${path}`);
    }
    const provider = this.providers.find(p => p.provide === key);
    if (!provider) throw new Error(`No provider for ${key.name}`);
    this.resolving.push(key);
    try {
      const value = "useValue" in provider
        ? provider.useValue
        : new (provider.useClass ?? key)(...(provider.deps ?? []).map(dep => this.get(dep)));
      this.instances.set(key, value);
      return value as T;
    } finally {
      this.resolving.pop();
    }
  }
}
```

## Explanation
A cache makes every token a singleton within the injector. A stack of tokens currently being resolved detects cycles: if a token appears again before it finished, the slice of the stack from its first occurrence is the cycle. `finally` keeps the stack correct even when an error is thrown.

## Hints
1. Keep a `Map` of created instances and return cached ones first.
2. Resolve `deps` recursively with `this.get(dep)` before calling `new`.
3. Track tokens being resolved in an array to report cycles.

## Tests
```test name="Singletons and swapping"
@@append
class Clock { now() { return 42; } }
class FakeClock extends Clock { override now() { return 7; } }
class Greeter { constructor(public clock: Clock) {} hello() { return "time " + this.clock.now(); } }
const injector = new Injector([{ provide: Clock }, { provide: Greeter, deps: [Clock] }]);
console.log(injector.get(Greeter).hello(), injector.get(Greeter) === injector.get(Greeter), injector.get(Greeter).clock === injector.get(Clock));
const test = new Injector([{ provide: Clock, useClass: FakeClock }, { provide: Greeter, deps: [Clock] }]);
console.log(test.get(Greeter).hello());
class Config { constructor(public url: string) {} }
console.log(new Injector([{ provide: Config, useValue: new Config("https://api") }]).get(Config).url);
@@expect
time 42 true true
time 7
https://api
```
```test name="Errors"
@@append
class A { constructor(public b: unknown) {} }
class B { constructor(public a: unknown) {} }
class Missing {}
try { new Injector([]).get(Missing); } catch (e) { console.log((e as Error).message); }
try { new Injector([{ provide: A, deps: [B] }, { provide: B, deps: [A] }]).get(A); } catch (e) { console.log((e as Error).message); }
@@expect
No provider for Missing
Circular dependency: A -> B -> A
```
