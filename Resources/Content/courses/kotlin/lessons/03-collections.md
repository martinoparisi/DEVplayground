## Read-only by default

`listOf`, `setOf` and `mapOf` create **read-only** collections; `mutableListOf` and friends create mutable ones. The standard library adds dozens of functional operations that take **lambdas**.

```kotlin
fun main() {
    val numbers = listOf(5, 3, 8, 1, 9, 2)
    val evens = numbers.filter { it % 2 == 0 }        // `it` = the single parameter
    val doubled = numbers.map { n -> n * 2 }
    println("$evens $doubled")
    println("sum=${numbers.sum()} max=${numbers.max()} sorted=${numbers.sorted()}")
    println(numbers.any { it > 8 })
    println(numbers.count { it > 2 })

    val cart = mutableListOf("apple")
    cart += "pear"
    cart.add(0, "fig")
    println(cart)
}
```

## Grouping and aggregating

Real data rarely fits in one list. `groupBy`, `associate`, `sortedBy` and `fold` turn raw records into answers:

```kotlin
data class Sale(val product: String, val city: String, val amount: Int)

fun main() {
    val sales = listOf(
        Sale("tea", "Rome", 4), Sale("coffee", "Milan", 7),
        Sale("tea", "Milan", 5), Sale("coffee", "Rome", 3), Sale("cake", "Rome", 9),
    )
    val byCity: Map<String, Int> = sales.groupBy { it.city }.mapValues { (_, list) -> list.sumOf { it.amount } }
    println(byCity)

    val best = sales.maxBy { it.amount }
    println("best: ${best.product} in ${best.city}")

    val ranking = sales.groupBy { it.product }
        .map { (product, list) -> product to list.sumOf { it.amount } }
        .sortedByDescending { it.second }
    println(ranking)

    val running = sales.fold(0) { acc, sale -> acc + sale.amount }
    println("total $running")
}
```

`a to b` creates a `Pair`; `(product, list) ->` destructures a map entry inside the lambda.

```quiz id=kt-coll-q1 type=predict skill=kt-collections lang=kotlin
? What does this print?
~~~
fun main() {
    val words = listOf("kiwi", "apple", "fig", "banana", "avocado")
    val result = words.filter { it.length > 3 }.groupBy { it.first() }.mapValues { it.value.size }
    println(result)
}
~~~
= {k=1, a=2, b=1}
> Words longer than 3 letters are grouped by first letter, keeping the order in which keys first appear.
```

```quiz id=kt-coll-q2 type=multiple skill=kt-collections
? Which calls return a **new** collection instead of modifying the original?
+ `list.sorted()`
+ `list.map { it * 2 }`
- `mutableList.sort()`
+ `list + 4`
> `sort()` sorts a mutable list in place; the others build new lists.
```

```exercise
kt-ex-sales-report
```

> [!SUMMARY]
> - Prefer read-only collections; use mutable ones locally when building results.
> - `filter`, `map`, `groupBy`, `sumOf`, `maxBy`, `fold` replace most loops.
> - In single-parameter lambdas, `it` names the parameter.
