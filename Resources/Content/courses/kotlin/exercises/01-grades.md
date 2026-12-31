---
id: kt-ex-grades
title: Letter grades
kind: write
difficulty: beginner
runtime: kotlin
lesson: kt-basics
skills: kt-basics
---
## Description
Write `fun letter(score: Int): String` using `when`:

| Score | Letter |
|-------|--------|
| 90–100 | A |
| 80–89 | B |
| 70–79 | C |
| 60–69 | D |
| 0–59 | F |
| anything else | `invalid` |

## Objective
Use `when` with ranges as an expression.

## Starter
```kotlin
fun letter(score: Int): String {
    return "F"
}
```

## Solution
```kotlin
fun letter(score: Int): String = when (score) {
    in 90..100 -> "A"
    in 80..89 -> "B"
    in 70..79 -> "C"
    in 60..69 -> "D"
    in 0..59 -> "F"
    else -> "invalid"
}
```

## Explanation
`when (score)` with `in a..b` branches reads like the grading table itself, and the `else` branch catches out-of-range values.

## Hints
1. `when (score) { in 90..100 -> "A" ... }`.
2. Ranges are inclusive on both ends.
3. Add an `else` for scores outside 0–100.

## Tests
```test name="Grades"
@@append
fun main() {
    println(listOf(100, 90, 89, 75, 60, 59, 0).joinToString(" ") { letter(it) })
}
@@expect
A A B C D F F
```
```test name="Invalid scores" hidden
@@append
fun main() {
    println("${letter(-1)} ${letter(101)}")
}
@@expect
invalid invalid
```
