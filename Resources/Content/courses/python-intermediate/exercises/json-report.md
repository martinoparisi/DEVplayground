---
id: py2-ex-json-report
title: JSON sales report
kind: write
difficulty: intermediate
runtime: python
lesson: py2-files-json
skills: py2-io
---
## Description
Standard input is a JSON array of orders: each has `customer`, `status` (`"paid"` or `"cancelled"`) and `items` (each with `name`, `price` and `qty`). Considering **paid** orders only, build a report with:

- `orders`: how many paid orders;
- `revenue`: the total of `price × qty`, rounded to 2 decimals;
- `top_customer`: the customer who spent the most (or `null` when there are none);
- `best_seller`: the item name with the highest total quantity (or `null`).

Write it to `report.json` with `indent=2` and sorted keys using `pathlib`, then print the file's contents.

## Objective
Parse JSON, aggregate data and write a JSON file.

## Checks
- require `json\.` Use the `json` module.

## Starter
```python
import json
import sys
from pathlib import Path

orders = json.load(sys.stdin)
report = {}
print(report)
```

## Solution
```python
import json
import sys
from collections import Counter
from pathlib import Path

orders = json.load(sys.stdin)
paid = [order for order in orders if order["status"] == "paid"]
spending = Counter()
quantities = Counter()
for order in paid:
    for item in order["items"]:
        spending[order["customer"]] += item["price"] * item["qty"]
        quantities[item["name"]] += item["qty"]

report = {
    "orders": len(paid),
    "revenue": round(sum(spending.values()), 2),
    "top_customer": spending.most_common(1)[0][0] if spending else None,
    "best_seller": quantities.most_common(1)[0][0] if quantities else None,
}
path = Path("report.json")
path.write_text(json.dumps(report, indent=2, sort_keys=True), encoding="utf-8")
print(path.read_text(encoding="utf-8"))
```

## Explanation
`json.load` turns the input into lists and dicts. Two `Counter`s accumulate spending per customer and quantity per item in a single pass; `most_common(1)` gives the leaders. `None` becomes `null` in the JSON output, and `sort_keys=True` makes the file stable and easy to compare.

## Hints
1. Filter first: `paid = [o for o in orders if o["status"] == "paid"]`.
2. Use `Counter()` objects and add `price * qty` per customer and `qty` per item name.
3. `Path("report.json").write_text(json.dumps(report, indent=2, sort_keys=True), encoding="utf-8")`.

## Tests
```test name="Report"
@@stdin
[
 {
  "customer": "Ada",
  "status": "paid",
  "items": [
   {
    "name": "tea",
    "price": 2.5,
    "qty": 4
   },
   {
    "name": "cake",
    "price": 4.2,
    "qty": 1
   }
  ]
 },
 {
  "customer": "Bob",
  "status": "cancelled",
  "items": [
   {
    "name": "coffee",
    "price": 3,
    "qty": 10
   }
  ]
 },
 {
  "customer": "Grace",
  "status": "paid",
  "items": [
   {
    "name": "coffee",
    "price": 3,
    "qty": 2
   },
   {
    "name": "tea",
    "price": 2.5,
    "qty": 1
   }
  ]
 },
 {
  "customer": "Ada",
  "status": "paid",
  "items": [
   {
    "name": "cake",
    "price": 4.2,
    "qty": 2
   }
  ]
 }
]
@@expect
{
  "best_seller": "tea",
  "orders": 3,
  "revenue": 31.1,
  "top_customer": "Ada"
}
```
```test name="Nothing paid" hidden
@@stdin
[{"customer": "Bob", "status": "cancelled", "items": [{"name": "tea", "price": 2, "qty": 1}]}]
@@expect
{
  "best_seller": null,
  "orders": 0,
  "revenue": 0,
  "top_customer": null
}
```
