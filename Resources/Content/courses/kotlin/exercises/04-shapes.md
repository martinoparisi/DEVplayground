---
id: kt-ex-shapes
title: Sealed shapes
kind: write
difficulty: intermediate
runtime: kotlin
lesson: kt-classes
skills: kt-classes
---
## Description
Define a sealed interface `Shape` with data classes `Circle(radius: Double)`, `Rect(width: Double, height: Double)` and `Square(side: Double)`. Write `fun area(shape: Shape): Double` with an exhaustive `when` (no `else`), and `fun describe(shape: Shape): String` that returns e.g. `Circle area 3.14` (two decimals, using `"%.2f".format(...)`).

## Objective
Model a closed set of cases with sealed types and data classes.

## Starter
```kotlin
interface Shape

fun area(shape: Shape): Double = 0.0

fun describe(shape: Shape): String = "unknown"
```

## Solution
```kotlin
sealed interface Shape
data class Circle(val radius: Double) : Shape
data class Rect(val width: Double, val height: Double) : Shape
data class Square(val side: Double) : Shape

fun area(shape: Shape): Double = when (shape) {
    is Circle -> Math.PI * shape.radius * shape.radius
    is Rect -> shape.width * shape.height
    is Square -> shape.side * shape.side
}

fun describe(shape: Shape): String = "${shape::class.simpleName} area ${"%.2f".format(java.util.Locale.US, area(shape))}"
```

## Explanation
Because `Shape` is sealed, `when` covers every subtype without an `else`, and each branch can read the subtype's properties thanks to smart casts. `shape::class.simpleName` gives the class name for the description.

## Hints
1. `sealed interface Shape` and `data class Circle(val radius: Double) : Shape`.
2. `when (shape) { is Circle -> ... }` — no else branch needed.
3. Format with `"%.2f".format(java.util.Locale.US, value)` to always get a dot as decimal separator.

## Tests
```test name="Areas"
@@append
fun main() {
    listOf(Circle(1.0), Rect(2.0, 3.0), Square(1.5)).forEach { println(describe(it)) }
}
@@expect
Circle area 3.14
Rect area 6.00
Square area 2.25
```
