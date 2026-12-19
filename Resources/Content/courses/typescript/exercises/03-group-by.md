---
id: ts-ex-group-by
title: A generic groupBy
kind: write
difficulty: intermediate
runtime: typescript
lesson: ts-generics
skills: ts-generics
---
## Description
Write a generic function

```typescript norun
function groupBy<T, K extends string>(items: T[], keyOf: (item: T) => K): Record<K, T[]>
```

that groups items into arrays by the key returned by `keyOf`, preserving the original order inside each group.

## Objective
Write a generic function whose output type depends on its inputs.

## Starter
```typescript
function groupBy(items: any[], keyOf: (item: any) => string): any {
  return {};
}
```

## Solution
```typescript
function groupBy<T, K extends string>(items: T[], keyOf: (item: T) => K): Record<K, T[]> {
  const groups = {} as Record<K, T[]>;
  for (const item of items) {
    const key = keyOf(item);
    (groups[key] ??= []).push(item);
  }
  return groups;
}
```

## Explanation
`T` ties the element type of the input array to the element type of the groups; `K` captures the possible keys, so the result type is `Record<K, T[]>`. `??=` creates the array the first time a key appears.

## Hints
1. Declare the type parameters `<T, K extends string>` and use them in the parameters and return type.
2. Start with an empty object typed as `Record<K, T[]>`.
3. For each item, compute the key and push the item into `groups[key]`, creating the array if needed (`??= []`).

## Tests
```test name="Groups words by length class"
@@append
const words = ["fig", "apple", "kiwi", "banana", "pear"];
const g = groupBy(words, (w) => (w.length > 4 ? "long" : "short"));
console.log(JSON.stringify(g));
@@expect
{"short":["fig","kiwi","pear"],"long":["apple","banana"]}
```
```test name="Typed result"
@@append
const people = [{ name: "Ada", team: "core" }, { name: "Bob", team: "web" }, { name: "Cy", team: "core" }];
const byTeam = groupBy(people, (p) => p.team);
const names: string[] = byTeam["core"].map((p) => p.name);
console.log(names.join(","));
@@expect
Ada,Cy
```

## Checks
- require `<\s*T\b` Make the function generic with a type parameter T.
- forbid `\bany\b` Use type parameters instead of any.
