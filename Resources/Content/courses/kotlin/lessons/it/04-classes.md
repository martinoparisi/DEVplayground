## Classi con meno codice ripetitivo

Un costruttore primario dichiara direttamente le proprietà. I blocchi `init` le validano, e `require` lancia una `IllegalArgumentException` con un messaggio:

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

## Data class

Per le classi che servono soprattutto a **contenere dati**, `data class` genera `equals`, `hashCode`, `toString`, `copy` e la destrutturazione:

```kotlin
data class Point(val x: Int, val y: Int)

fun main() {
    val a = Point(1, 2)
    val b = a.copy(y = 5)                 // copy with changes; a is unchanged
    val (x, y) = b                        // destructuring
    println("$a $b ${a == Point(1, 2)} $x,$y")
}
```

## Sealed class: un insieme chiuso di casi

Una classe (o interface) `sealed` ha un insieme fisso di sottoclassi noto in fase di compilazione. Insieme a `when`, il compilatore verifica che tu abbia gestito ogni caso — ideale per stati e risultati:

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

Dentro ogni ramo `is` il valore viene convertito automaticamente (smart cast) nella sottoclasse, quindi `p.last4` è disponibile. Non serve un ramo `else` — e se aggiungi un nuovo tipo di pagamento, ogni `when` che lo ha dimenticato smette di compilare.

```quiz id=kt-classes-q1 type=predict skill=kt-classes lang=kotlin
? Che cosa stampa?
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
> `==` confronta i dati (equals generato); `===` confronta l'identità — due oggetti diversi.
```

```quiz id=kt-classes-q2 type=single skill=kt-classes
? Perché `when (p)` su un'interface sealed può omettere il ramo `else`?
+ Il compilatore conosce ogni sottotipo, quindi può dimostrare che i casi sono esaustivi
- `when` non ha mai bisogno di un `else`
- I tipi sealed possono avere una sola sottoclasse
> Le gerarchie sealed sono chiuse, il che permette il controllo di esaustività.
```

```exercise
kt-ex-shapes
```

> [!SUMMARY]
> - I costruttori primari dichiarano le proprietà; `init`/`require` le validano.
> - `data class` dà gratis la semantica di valore, `copy` e la destrutturazione.
> - Gerarchie sealed + `when` = diramazioni esaustive controllate dal compilatore.
