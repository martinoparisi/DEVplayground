## Un linguaggio moderno per la JVM

Kotlin gira sulla Java Virtual Machine (e su Android, dove è il linguaggio preferito), ma toglie gran parte delle formalità di Java: niente punti e virgola, inferenza dei tipi e sicurezza rispetto ai null integrata nel sistema dei tipi.

```kotlin
fun main() {
    val language = "Kotlin"        // read-only
    var version = 1                // mutable
    version += 1
    println("Hello from $language $version!")
    println("Uppercase: ${language.uppercase()}, length ${language.length}")
}
```

- `val` dichiara un valore di sola lettura, `var` una variabile. Preferisci `val`: è più facile ragionare sul codice quando i valori non cambiano.
- Template di stringa: `$name` inserisce un valore, `${espressione}` qualsiasi espressione.
- Una `fun main()` a livello principale è il punto d'ingresso del programma — non serve una classe.

## Funzioni

I parametri hanno un tipo; una funzione fatta di una sola espressione può usare `=` invece di un corpo. Gli argomenti predefiniti e con nome sostituiscono molti overload:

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

## `when` e intervalli

`when` è uno `switch` potente che è anche un'espressione:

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
? Che cosa stampa?
~~~
fun label(x: Int, prefix: String = "#", suffix: String = "") = "$prefix$x$suffix"

fun main() {
    println(label(5) + " " + label(7, suffix = "!") + " " + label(1, "n="))
}
~~~
= #5 #7! n=1
> I valori predefiniti riempiono gli argomenti mancanti; gli argomenti con nome possono saltare quelli precedenti.
```

```quiz id=kt-basics-q2 type=single skill=kt-basics
? Quale riga **non** compila?
- `val a = 3`
- `var b = "x"; b = "y"`
+ `val c = 1; c = 2`
- `val d: Long = 5`
> Un `val` non si può riassegnare.
```

> [!NOTE] Compilare Kotlin
> Kotlin richiede un JDK più il compilatore Kotlin (`brew install kotlin`, oppure il pulsante di download in Impostazioni › Runtime). Il compilatore impiega qualche secondo a ogni esecuzione — avvia una JVM.

```exercise
kt-ex-grades
```

> [!SUMMARY]
> - `val` per i valori di sola lettura, `var` solo quando serve.
> - Funzioni a espressione, argomenti predefiniti e con nome mantengono breve il codice.
> - `when` sostituisce switch e catene di if; gli intervalli usano `..`, `downTo` e `step`.
