## The billion-dollar mistake, fixed

In Java any reference can be `null`, and forgetting a check crashes with a `NullPointerException`. Kotlin splits types in two: `String` can **never** be null, `String?` **may** be null. The compiler refuses to call methods on a nullable value until you've handled the null case.

```kotlin
fun main() {
    val name: String = "Ada"
    val nickname: String? = null

    println(name.length)
    // println(nickname.length)          // compile error: only safe (?.) or non-null asserted (!!) calls allowed
    println(nickname?.length)            // safe call: null instead of a crash
    println(nickname?.length ?: 0)       // Elvis: a default for null

    if (nickname != null) {
        println(nickname.length)         // smart cast: inside the if it's a String
    }
}
```

## The null-handling toolbox

| Tool | Meaning |
|------|---------|
| `a?.b` | call/read `b` only if `a` isn't null, otherwise `null` |
| `a ?: b` | `a` if non-null, else `b` (Elvis) |
| `a?.let { … }` | run the block with `it` = `a` when `a` isn't null |
| `a!!` | "I'm sure it's not null" — throws if it is. Avoid. |
| `toIntOrNull()` | conversions that return null instead of throwing |

```kotlin
data class User(val name: String, val email: String?)

fun domainOf(user: User?): String =
    user?.email?.substringAfter('@')?.lowercase() ?: "unknown"

fun main() {
    val users = listOf(User("ada", "Ada@Example.com"), User("bob", null))
    users.forEach { println("${it.name}: ${domainOf(it)}") }
    println(domainOf(null))
    val age = "42".toIntOrNull()?.plus(1)
    val bad = "4x2".toIntOrNull()
    println("$age $bad")
}
```

Chains of safe calls stop at the first `null`, and the Elvis operator gives the whole expression a fallback.

```quiz id=kt-null-q1 type=predict skill=kt-null lang=kotlin
? What does this print?
~~~
fun main() {
    val values = listOf("10", "x", null, "5")
    val total = values.sumOf { it?.toIntOrNull() ?: 0 }
    val firstBad = values.firstOrNull { it?.toIntOrNull() == null }
    println("$total $firstBad")
}
~~~
= 15 x
> Invalid strings and nulls count as 0; "x" is the first element whose conversion is null.
```

```quiz id=kt-null-q2 type=truefalse skill=kt-null
? `val s: String = null` compiles in Kotlin.
= false
> Only nullable types (`String?`) accept `null`.
```

```exercise
kt-ex-parse-config
```

> [!SUMMARY]
> - `T` is non-null, `T?` is nullable — the compiler tracks the difference.
> - Use `?.`, `?:`, `let` and smart casts; reserve `!!` for truly impossible nulls.
> - Prefer `...OrNull()` functions over exceptions for expected failures.
