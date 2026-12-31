---
id: kt-ex-parse-config
title: Null-safe configuration
kind: write
difficulty: intermediate
runtime: kotlin
lesson: kt-null
skills: kt-null
---
## Description
`settings` maps keys to raw strings (values may be missing or malformed). Write `fun port(settings: Map<String, String?>): Int` that returns the `"port"` value as an integer when it is a valid number between 1 and 65535, and `8080` otherwise. Do not use `!!` and do not throw.

## Objective
Chain `?.`, `toIntOrNull`, `takeIf` and `?:`.

## Starter
```kotlin
fun port(settings: Map<String, String?>): Int {
    return settings["port"]!!.toInt()
}
```

## Solution
```kotlin
fun port(settings: Map<String, String?>): Int =
    settings["port"]?.trim()?.toIntOrNull()?.takeIf { it in 1..65535 } ?: 8080
```

## Explanation
Each step may produce `null`: missing key, null value, not a number, or out of range (`takeIf` returns null when the condition fails). The Elvis operator supplies the default once, at the end.

## Hints
1. `settings["port"]` is already nullable: continue with `?.`.
2. `toIntOrNull()` converts without throwing.
3. `takeIf { it in 1..65535 }` turns invalid numbers into null; finish with `?: 8080`.

## Tests
```test name="Valid and missing"
@@append
fun main() {
    println("${port(mapOf("port" to "3000"))} ${port(mapOf())} ${port(mapOf("port" to null))}")
}
@@expect
3000 8080 8080
```
```test name="Malformed values" hidden
@@append
fun main() {
    println("${port(mapOf("port" to "http"))} ${port(mapOf("port" to "70000"))} ${port(mapOf("port" to " 443 "))}")
}
@@expect
8080 8080 443
```
