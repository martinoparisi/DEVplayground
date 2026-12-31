## Di sola lettura per default

`listOf`, `setOf` e `mapOf` creano collezioni **di sola lettura**; `mutableListOf` e simili creano collezioni modificabili. La libreria standard aggiunge decine di operazioni funzionali che accettano delle **lambda**.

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

## Raggruppare e aggregare

I dati reali raramente stanno in una sola lista. `groupBy`, `associate`, `sortedBy` e `fold` trasformano record grezzi in risposte:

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

`a to b` crea una `Pair`; `(product, list) ->` destruttura una voce di una map dentro la lambda.

```quiz id=kt-coll-q1 type=predict skill=kt-collections lang=kotlin
? Che cosa stampa?
~~~
fun main() {
    val words = listOf("kiwi", "apple", "fig", "banana", "avocado")
    val result = words.filter { it.length > 3 }.groupBy { it.first() }.mapValues { it.value.size }
    println(result)
}
~~~
= {k=1, a=2, b=1}
> Le parole più lunghe di 3 lettere vengono raggruppate per iniziale, mantenendo l'ordine in cui le chiavi compaiono per la prima volta.
```

```quiz id=kt-coll-q2 type=multiple skill=kt-collections
? Quali chiamate restituiscono una **nuova** collezione invece di modificare l'originale?
+ `list.sorted()`
+ `list.map { it * 2 }`
- `mutableList.sort()`
+ `list + 4`
> `sort()` ordina sul posto una lista modificabile; le altre costruiscono liste nuove.
```

```exercise
kt-ex-sales-report
```

> [!SUMMARY]
> - Preferisci le collezioni di sola lettura; usa quelle modificabili in locale quando costruisci i risultati.
> - `filter`, `map`, `groupBy`, `sumOf`, `maxBy`, `fold` sostituiscono la maggior parte dei cicli.
> - Nelle lambda con un solo parametro, `it` dà il nome al parametro.
