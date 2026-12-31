## Classes with less boilerplate

A primary constructor declares properties directly. `init` blocks validate them, and `require` throws `IllegalArgumentException` with a message:

```kotlin
class Thermostat(val room: String, target: Double) {
    var target: Double = target
        set(value) {
            require(value in 5.0..30.0) { "target must be between 5 and 30" }
            field = value
        }

    init {
        require(room.isNotBlank()) { "room name required" }
    }

    fun describe() = "$room → $target°C"
}

fun main() {
    val t = Thermostat("Kitchen", 20.5)
    t.target = 22.0
    println(t.describe())
    try {
        t.target = 40.0
    } catch (e: IllegalArgumentException) {
        println("rejected: ${e.message}")
    }
}
```

## Data classes

For classes that mainly **hold data**, `data class` generates `equals`, `hashCode`, `toString`, `copy` and destructuring:

```kotlin
data class Point(val x: Int, val y: Int)

fun main() {
    val a = Point(1, 2)
    val b = a.copy(y = 5)                 // copy with changes; a is unchanged
    val (x, y) = b                        // destructuring
    println("$a $b ${a == Point(1, 2)} $x,$y")
}
```

## Sealed classes: a closed set of cases

A `sealed` class (or interface) has a fixed set of subclasses known at compile time. Combined with `when`, the compiler checks you handled every case — ideal for states and results:

```kotlin
sealed interface Payment {
    data class Card(val last4: String) : Payment
    data class Transfer(val iban: String) : Payment
    data object Cash : Payment
}

fun label(p: Payment): String = when (p) {
    is Payment.Card -> "card ending ${p.last4}"
    is Payment.Transfer -> "transfer from ${p.iban.take(4)}…"
    Payment.Cash -> "cash"
}

fun main() {
    listOf(Payment.Card("4242"), Payment.Transfer("IT60X0542811101000000123456"), Payment.Cash)
        .forEach { println(label(it)) }
}
```

Inside each `is` branch the value is smart-cast to the subclass, so `p.last4` is available. No `else` branch is needed — and if you add a new payment type, every `when` that forgot it stops compiling.

```quiz id=kt-classes-q1 type=predict skill=kt-classes lang=kotlin
? What does this print?
~~~
data class Book(val title: String, val pages: Int)

fun main() {
    val a = Book("Kotlin", 300)
    val b = a.copy(pages = 320)
    val c = Book("Kotlin", 300)
    println("${a == c} ${a === c} ${b.pages}")
}
~~~
= true false 320
> `==` compares data (generated equals); `===` compares identity — two different objects.
```

```quiz id=kt-classes-q2 type=single skill=kt-classes
? Why can `when (p)` over a sealed interface omit the `else` branch?
+ The compiler knows every subtype, so it can prove the cases are exhaustive
- `when` never needs an `else`
- Sealed types can only have one subclass
> Sealed hierarchies are closed, which enables exhaustiveness checking.
```

```exercise
kt-ex-shapes
```

> [!SUMMARY]
> - Primary constructors declare properties; `init`/`require` validate them.
> - `data class` gives value semantics, `copy` and destructuring for free.
> - Sealed hierarchies + `when` = exhaustive, compiler-checked branching.
