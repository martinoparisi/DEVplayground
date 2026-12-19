## A modern language for the JVM

Kotlin runs on the Java Virtual Machine (and on Android, where it is the preferred language), but it removes a lot of Java's ceremony: no semicolons, type inference, and null safety built into the type system.

```kotlin
fun main() {
    val language = "Kotlin"        // read-only
    var version = 1                // mutable
    version += 1
    println("Hello from $language $version!")
    println("Uppercase: ${language.uppercase()}, length ${language.length}")
}
```

- `val` declares a read-only value, `var` a variable. Prefer `val`: code is easier to reason about when values don't change.
- String templates: `$name` inserts a value, `${expression}` any expression.
- A top-level `fun main()` is the program's entry point — no class needed.

## Functions

Parameters have types; a function with a single expression can use `=` instead of a body. Default and named arguments replace many overloads:

```kotlin
fun area(width: Double, height: Double = width) = width * height

fun greet(name: String, greeting: String = "Hello", punctuation: Char = '!'): String {
    return "$greeting, $name$punctuation"
}

fun main() {
    println(area(3.0))                       // square: height defaults to width
    println(area(2.0, 5.0))
    println(greet("Ada"))
    println(greet("Linus", punctuation = '.'))   // named argument
}
```

## `when` and ranges

`when` is a powerful `switch` that is also an expression:

```kotlin
fun classify(n: Int): String = when {
    n < 0 -> "negative"
    n == 0 -> "zero"
    n in 1..9 -> "digit"
    else -> "large"
}

fun main() {
    for (n in listOf(-3, 0, 7, 42)) println("$n is ${classify(n)}")
    for (i in 10 downTo 0 step 5) print("$i ")
    println()
}
```

```quiz id=kt-basics-q1 type=predict skill=kt-basics lang=kotlin
? What does this print?
~~~
fun label(x: Int, prefix: String = "#", suffix: String = "") = "$prefix$x$suffix"

fun main() {
    println(label(5) + " " + label(7, suffix = "!") + " " + label(1, "n="))
}
~~~
= #5 #7! n=1
> Defaults fill missing arguments; named arguments can skip over earlier ones.
```

```quiz id=kt-basics-q2 type=single skill=kt-basics
? Which line does **not** compile?
- `val a = 3`
- `var b = "x"; b = "y"`
+ `val c = 1; c = 2`
- `val d: Long = 5`
> A `val` can't be reassigned.
```

> [!NOTE] Compiling Kotlin
> Kotlin needs a JDK plus the Kotlin compiler (`brew install kotlin`, or the download button in Settings › Runtimes). The compiler takes a few seconds per run — it starts a JVM.

```exercise
kt-ex-grades
```

> [!SUMMARY]
> - `val` for read-only values, `var` only when needed.
> - Expression-bodied functions, default and named arguments keep code short.
> - `when` replaces switch and if-chains; ranges use `..`, `downTo` and `step`.
