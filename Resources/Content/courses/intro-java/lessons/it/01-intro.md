## Tutto vive in una classe

Il codice Java è organizzato in **classi**. Un programma eseguibile ha bisogno di una classe con un metodo `main`. Con un JDK moderno puoi eseguire direttamente un singolo file sorgente — ed è proprio ciò che fa Dev Playground (`java Main.java`), compilandolo prima in memoria.

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Hello from Java!");
    }
}
```

- `public class Main` — il nome della classe deve corrispondere al nome del file (`Main.java`).
- `public static void main(String[] args)` — il punto d'ingresso: `static` significa che appartiene alla classe, non a un oggetto; `void` significa che non restituisce nulla.
- `System.out.println` stampa una riga.

## Tipi

Java è a tipizzazione statica. I tipi primitivi (`int`, `long`, `double`, `boolean`, `char`) contengono direttamente i valori; tutto il resto — comprese `String` e gli array — è un oggetto.

```java
public class Main {
    public static void main(String[] args) {
        int lessons = 16;
        double hours = 4.5;
        boolean done = false;
        String name = "Ada";
        int[] scores = {92, 78, 85};
        var total = 0;                 // type inferred as int
        for (int s : scores) total += s;
        System.out.printf("%s: %d lessons, %.1f h, done=%b, total=%d%n", name, lessons, hours, done, total);
        System.out.println("7 / 2 = " + 7 / 2 + ", 7 / 2.0 = " + 7 / 2.0);
    }
}
```

La concatenazione di stringhe con `+` converte automaticamente i numeri. Confronta le stringhe con `.equals()`, mai con `==` (che confronta l'identità degli oggetti).

```quiz id=java-intro-q1 type=predict skill=java-basics lang=java
? Che cosa stampa?
~~~
public class Main {
    public static void main(String[] args) {
        String a = "Java";
        int n = 3;
        System.out.println(a + n + 1);
        System.out.println(n + 1 + a);
    }
}
~~~
= Java31
= 4Java
> `+` viene valutato da sinistra a destra: appena è coinvolta una String concatena; prima di allora, i numeri si sommano.
```

## Metodi

I metodi statici sono le funzioni di Java. Parametri e valori di ritorno hanno un tipo:

```java
public class Main {
    static boolean isLeapYear(int year) {
        return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    }

    static String describe(int year) {
        return year + (isLeapYear(year) ? " is" : " is not") + " a leap year";
    }

    public static void main(String[] args) {
        for (int y : new int[] {1900, 2000, 2024}) {
            System.out.println(describe(y));
        }
    }
}
```

## Errori in fase di compilazione

Gli errori di tipo vengono trovati prima dell'esecuzione:

```java error
public class Main {
    public static void main(String[] args) {
        int count = "three";
        System.out.println(count);
    }
}
```

`incompatible types: String cannot be converted to int` — il compilatore di Java è severo, e così trova presto intere categorie di bug.

```quiz id=java-intro-q2 type=single skill=java-basics
? Come si confronta il contenuto di due String in Java?
+ `a.equals(b)`
- `a == b`
- `a === b`
> `==` confronta i riferimenti; due stringhe uguali possono essere oggetti diversi.
```

```quiz id=java-intro-q3 type=truefalse skill=java-basics
? In Java un metodo deve dichiarare il tipo del valore che restituisce (oppure `void`).
= true
> Il tipo di ritorno fa parte della firma di ogni metodo.
```

```exercise
java-ex-max
```

> [!SUMMARY]
> - I programmi Java sono classi; l'esecuzione parte da `public static void main(String[] args)`.
> - Tipi statici: primitivi e oggetti (`String`, array). Confronta le stringhe con `.equals`.
> - Metodi statici con parametri e ritorni tipizzati; il compilatore trova gli errori di tipo.
