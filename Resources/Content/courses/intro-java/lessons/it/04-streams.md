## Lambda e riferimenti a metodi

Una **lambda** è una breve funzione anonima: `(a, b) -> a + b`. Ovunque Java si aspetti un'interface con un solo metodo (un'*interface funzionale* come `Comparator`, `Predicate` o `Function`), puoi passare una lambda o un riferimento a metodo come `String::length`.

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<String> words = new ArrayList<>(List.of("stream", "map", "filter", "collect", "of"));
        words.sort(Comparator.comparing(String::length).thenComparing(Comparator.naturalOrder()));
        System.out.println(words);
        words.removeIf(w -> w.length() < 3);
        words.forEach(w -> System.out.print(w.toUpperCase() + " "));
        System.out.println();
    }
}
```

## Stream

Uno **stream** è una pipeline su una collezione: una sorgente, zero o più operazioni intermedie (`filter`, `map`, `sorted`…) e un'operazione terminale (`collect`, `count`, `sum`…). Non viene eseguito nulla fino all'operazione terminale.

```java
import java.util.*;
import java.util.stream.*;

public class Main {
    record Order(String customer, String product, double amount) {}

    public static void main(String[] args) {
        List<Order> orders = List.of(
            new Order("Ada", "book", 12.5), new Order("Linus", "laptop", 999),
            new Order("Ada", "pen", 1.5), new Order("Grace", "book", 15), new Order("Linus", "mouse", 25));

        double total = orders.stream().mapToDouble(Order::amount).sum();
        List<String> bigSpenders = orders.stream()
            .filter(o -> o.amount() > 20)
            .map(Order::customer)
            .distinct()
            .sorted()
            .toList();
        Map<String, Double> perCustomer = orders.stream()
            .collect(Collectors.groupingBy(Order::customer, TreeMap::new, Collectors.summingDouble(Order::amount)));

        System.out.printf("total %.2f%n", total);
        System.out.println(bigSpenders);
        System.out.println(perCustomer);
    }
}
```

## Eccezioni

Gli errori vengono segnalati con le **eccezioni**. `try`/`catch` le gestisce; `finally` (o il try-with-resources) viene sempre eseguito. Le eccezioni **checked** (come `IOException`) vanno catturate o dichiarate con `throws`; quelle **unchecked** (sottoclassi di `RuntimeException`, come `IllegalArgumentException`) no.

```java
public class Main {
    static int parsePercent(String text) {
        int value;
        try {
            value = Integer.parseInt(text.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("not a number: " + text, e);
        }
        if (value < 0 || value > 100) throw new IllegalArgumentException("out of range: " + value);
        return value;
    }

    public static void main(String[] args) {
        for (String input : new String[] {"42", " 7 ", "abc", "150"}) {
            try {
                System.out.println(parsePercent(input));
            } catch (IllegalArgumentException e) {
                System.out.println("error: " + e.getMessage());
            }
        }
    }
}
```

```quiz id=java-streams-q1 type=predict skill=java-streams lang=java
? Che cosa stampa?
~~~
import java.util.stream.*;
public class Main {
    public static void main(String[] args) {
        String result = IntStream.rangeClosed(1, 10)
            .filter(n -> n % 3 == 0)
            .mapToObj(n -> "#" + n)
            .collect(Collectors.joining(","));
        System.out.println(result);
    }
}
~~~
= #3,#6,#9
> Solo i multipli di 3 tra 1 e 10 superano il filtro.
```

```quiz id=java-streams-q2 type=truefalse skill=java-streams
? `list.stream().filter(x -> x > 0)` da solo scorre già la lista.
= false
> Gli stream sono pigri: le operazioni intermedie vengono eseguite solo quando si chiama un'operazione terminale.
```

```exercise
java-ex-orders
```

> [!SUMMARY]
> - Lambda e riferimenti a metodi implementano in modo conciso le interface funzionali.
> - Stream: sorgente → operazioni intermedie → un'operazione terminale; sono pigri.
> - Lancia `IllegalArgumentException` per l'input non valido; cattura le eccezioni dove sai gestirle.
