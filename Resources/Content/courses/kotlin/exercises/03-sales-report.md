---
id: kt-ex-sales-report
title: Sales report
kind: write
difficulty: intermediate
runtime: kotlin
lesson: kt-collections
skills: kt-collections
---
## Description
Given a list of `Sale(product, amount)`, write `fun report(sales: List<Sale>): List<String>` returning one line per product, formatted `product: total`, sorted by total (highest first) and then by product name. Skip sales with a negative amount.

## Objective
Combine `filter`, `groupBy`, `sumOf`, and multi-key sorting.

## Starter
```kotlin
data class Sale(val product: String, val amount: Int)

fun report(sales: List<Sale>): List<String> =
    sales.map { "${it.product}: ${it.amount}" }
```

## Solution
```kotlin
data class Sale(val product: String, val amount: Int)

fun report(sales: List<Sale>): List<String> =
    sales.filter { it.amount >= 0 }
        .groupBy { it.product }
        .map { (product, list) -> product to list.sumOf { it.amount } }
        .sortedWith(compareByDescending<Pair<String, Int>> { it.second }.thenBy { it.first })
        .map { (product, total) -> "$product: $total" }
```

## Explanation
`groupBy` builds a map product → sales, `sumOf` totals each group, and `compareByDescending(...).thenBy(...)` sorts by two keys.

## Hints
1. Filter out negative amounts first.
2. `groupBy { it.product }`, then `map` each entry to `product to total`.
3. Sort with `sortedWith(compareByDescending<Pair<String, Int>> { it.second }.thenBy { it.first })`.

## Tests
```test name="Report"
@@append
fun main() {
    val sales = listOf(Sale("tea", 4), Sale("cake", 9), Sale("tea", 5), Sale("coffee", 9), Sale("cake", -2))
    report(sales).forEach(::println)
}
@@expect
cake: 9
coffee: 9
tea: 9
```
```test name="Different totals" hidden
@@append
fun main() {
    println(report(listOf(Sale("a", 1), Sale("b", 3), Sale("a", 1))))
}
@@expect
[b: 3, a: 2]
```
