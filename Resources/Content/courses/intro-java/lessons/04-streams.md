## Lambdas and method references

A **lambda** is a short anonymous function: `(a, b) -> a + b`. Wherever Java expects a single-method interface (a *functional interface* such as `Comparator`, `Predicate` or `Function`), you can pass a lambda or a method reference like `String::length`.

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

## Streams

A **stream** is a pipeline over a collection: a source, zero or more intermediate operations (`filter`, `map`, `sorted`…) and one terminal operation (`collect`, `count`, `sum`…). Nothing runs until the terminal operation.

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

## Exceptions

Errors are signalled with **exceptions**. `try`/`catch` handles them; `finally` (or try-with-resources) always runs. **Checked** exceptions (like `IOException`) must be caught or declared with `throws`; **unchecked** ones (subclasses of `RuntimeException`, like `IllegalArgumentException`) don't have to be.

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
? What does this print?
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
> Only multiples of 3 between 1 and 10 survive the filter.
```

```quiz id=java-streams-q2 type=truefalse skill=java-streams
? `list.stream().filter(x -> x > 0)` on its own already loops over the list.
= false
> Streams are lazy: intermediate operations run only when a terminal operation is called.
```

```exercise
java-ex-orders
```

> [!SUMMARY]
> - Lambdas and method references implement functional interfaces concisely.
> - Streams: source → intermediate operations → one terminal operation; they're lazy.
> - Throw `IllegalArgumentException` for bad input; catch exceptions where you can handle them.
