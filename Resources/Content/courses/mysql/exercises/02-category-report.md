---
id: my-ex-category-report
title: Category report
kind: write
difficulty: intermediate
runtime: mysql
lesson: my-reporting
skills: my-reporting
dataset: shop
ordered: true
---
## Description
For each product category return:

- `category`;
- `products`: number of products;
- `low_stock`: how many have `stock < 20`;
- `names`: the product names in alphabetical order, separated by `, `.

Order by `products` descending, then `category`.

## Objective
Use COUNT, conditional aggregation and GROUP_CONCAT.

## Starter
```sql
SELECT category, COUNT(*) AS products FROM products GROUP BY category;
```

## Solution
```sql
SELECT category,
       COUNT(*) AS products,
       SUM(IF(stock < 20, 1, 0)) AS low_stock,
       GROUP_CONCAT(name ORDER BY name SEPARATOR ', ') AS names
FROM products
GROUP BY category
ORDER BY products DESC, category;
```

## Explanation
`SUM(IF(...))` counts the rows that satisfy the condition, and `GROUP_CONCAT` with `ORDER BY` and a custom separator produces a readable list per category.

## Hints
1. `SUM(IF(stock < 20, 1, 0))` counts low-stock products.
2. `GROUP_CONCAT(name ORDER BY name SEPARATOR ', ')`.
3. Sort with `ORDER BY products DESC, category`.

## Tests
```test name="Report"
```
