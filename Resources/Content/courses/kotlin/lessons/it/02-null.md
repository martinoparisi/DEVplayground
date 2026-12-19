## L'errore da un miliardo di dollari, corretto

In Java qualsiasi riferimento può essere `null`, e dimenticare un controllo provoca un crash con una `NullPointerException`. Kotlin divide i tipi in due: `String` non può **mai** essere null, `String?` **può** essere null. Il compilatore rifiuta di chiamare metodi su un valore nullable finché non hai gestito il caso null.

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

## Gli strumenti per i null

| Strumento | Significato |
|------|---------|
| `a?.b` | chiama/legge `b` solo se `a` non è null, altrimenti `null` |
| `a ?: b` | `a` se non è null, altrimenti `b` (Elvis) |
| `a?.let { … }` | esegue il blocco con `it` = `a` quando `a` non è null |
| `a!!` | «sono sicuro che non è null» — lancia un'eccezione se lo è. Evitalo. |
| `toIntOrNull()` | conversioni che restituiscono null invece di lanciare eccezioni |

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

Le catene di chiamate sicure si fermano al primo `null`, e l'operatore Elvis dà all'intera espressione un valore di ripiego.

```quiz id=kt-null-q1 type=predict skill=kt-null lang=kotlin
? Che cosa stampa?
~~~
fun main() {
    val values = listOf("10", "x", null, "5")
    val total = values.sumOf { it?.toIntOrNull() ?: 0 }
    val firstBad = values.firstOrNull { it?.toIntOrNull() == null }
    println("$total $firstBad")
}
~~~
= 15 x
> Le stringhe non valide e i null contano 0; "x" è il primo elemento la cui conversione dà null.
```

```quiz id=kt-null-q2 type=truefalse skill=kt-null
? `val s: String = null` compila in Kotlin.
= false
> Solo i tipi nullable (`String?`) accettano `null`.
```

```exercise
kt-ex-parse-config
```

> [!SUMMARY]
> - `T` non è nullable, `T?` sì — il compilatore tiene traccia della differenza.
> - Usa `?.`, `?:`, `let` e gli smart cast; riserva `!!` ai null davvero impossibili.
> - Preferisci le funzioni `...OrNull()` alle eccezioni per i fallimenti previsti.
