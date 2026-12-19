---
id: js2-ex-inventory
title: Stock levels with Map and Set
kind: write
difficulty: intermediate
runtime: node
lesson: js2-collections
skills: js2-collections
---
## Description
A warehouse logs stock movements like `{ sku: "mug", qty: 10 }` (negative `qty` = items leaving). Write:

- `stockLevels(movements)` → a **`Map`** from SKU to current quantity, in first-seen order, without the SKUs whose quantity is exactly 0;
- `restockList(levels, minimum)` → an array of the SKUs with less than `minimum` items, lowest quantity first (ties: alphabetical);
- `allTags(products)` → the sorted list of distinct tags, where each product has a `tags` array.

## Objective
Aggregate with Map and deduplicate with Set.

## Checks
- require `new Map` Use a `Map` for the stock levels.
- require `new Set` Use a `Set` to remove duplicate tags.

## Starter
```javascript
function stockLevels(movements) {
  return {};
}

function restockList(levels, minimum) {
  return [];
}

function allTags(products) {
  return [];
}
```

## Solution
```javascript
function stockLevels(movements) {
  const levels = new Map();
  for (const { sku, qty } of movements) {
    levels.set(sku, (levels.get(sku) ?? 0) + qty);
  }
  for (const [sku, qty] of levels) {
    if (qty === 0) levels.delete(sku);
  }
  return levels;
}

function restockList(levels, minimum) {
  return [...levels]
    .filter(([, qty]) => qty < minimum)
    .sort(([skuA, a], [skuB, b]) => a - b || skuA.localeCompare(skuB))
    .map(([sku]) => sku);
}

function allTags(products) {
  return [...new Set(products.flatMap(p => p.tags))].sort();
}
```

## Explanation
`levels.get(sku) ?? 0` starts each SKU at zero; a Map keeps insertion order and allows deleting entries while iterating. `[...levels]` turns the Map into `[sku, qty]` pairs that can be filtered and sorted; `a - b || ...` falls back to the name only when quantities tie. `flatMap` collects every tag and a Set drops the duplicates.

## Hints
1. `levels.set(sku, (levels.get(sku) ?? 0) + qty)` inside a `for…of` over the movements.
2. Spread the Map into pairs: `[...levels].filter(([, qty]) => qty < minimum)`.
3. `[...new Set(products.flatMap(p => p.tags))].sort()`.

## Tests
```test name="Levels and restock"
@@append
const moves = [{ sku: "mug", qty: 10 }, { sku: "pen", qty: 5 }, { sku: "mug", qty: -7 }, { sku: "cap", qty: 2 }, { sku: "pen", qty: -5 }, { sku: "ink", qty: 2 }];
const levels = stockLevels(moves);
console.log(levels instanceof Map, JSON.stringify([...levels]));
console.log(restockList(levels, 3));
@@expect
true [["mug",3],["cap",2],["ink",2]]
[ 'cap', 'ink' ]
```
```test name="Distinct tags"
@@append
console.log(allTags([{ tags: ["web", "js"] }, { tags: [] }, { tags: ["css", "web"] }]));
@@expect
[ 'css', 'js', 'web' ]
```
```test name="Empty input" hidden
@@append
console.log(stockLevels([]).size, restockList(new Map(), 5), allTags([]));
@@expect
0 [] []
```
