---
id: java-ex-orders
title: Order statistics with streams
kind: write
difficulty: intermediate
runtime: java
lesson: java-streams
skills: java-streams
---
## Description
Each input line is `customer,product,amount` (amount has two decimals). Skip lines that don't have exactly three fields or whose amount isn't a number. Print the total per customer, highest first (ties alphabetically), with two decimals:

```text
Linus 1024.00
Grace 15.00
Ada 14.00
```

Then print `skipped N` with the number of invalid lines.

## Objective
Parse with exceptions, then aggregate with streams and `Collectors.groupingBy`.

## Starter
```java file=Main.java
import java.io.*;
import java.util.*;
import java.util.stream.*;

public class Main {
    record Order(String customer, double amount) {}

    public static void main(String[] args) throws IOException {
        BufferedReader reader = new BufferedReader(new InputStreamReader(System.in));
        List<String> lines = reader.lines().toList();
        System.out.println(lines.size());
    }
}
```

## Solution
```java file=Main.java
import java.io.*;
import java.util.*;
import java.util.stream.*;

public class Main {
    record Order(String customer, double amount) {}

    public static void main(String[] args) throws IOException {
        BufferedReader reader = new BufferedReader(new InputStreamReader(System.in));
        List<Order> orders = new ArrayList<>();
        int skipped = 0;
        for (String line : reader.lines().toList()) {
            if (line.isBlank()) continue;
            String[] parts = line.split(",");
            try {
                if (parts.length != 3) throw new IllegalArgumentException();
                orders.add(new Order(parts[0].trim(), Double.parseDouble(parts[2].trim())));
            } catch (IllegalArgumentException e) {
                skipped++;
            }
        }
        orders.stream()
            .collect(Collectors.groupingBy(Order::customer, Collectors.summingDouble(Order::amount)))
            .entrySet().stream()
            .sorted(Map.Entry.<String, Double>comparingByValue().reversed().thenComparing(Map.Entry.comparingByKey()))
            .forEach(e -> System.out.printf(Locale.US, "%s %.2f%n", e.getKey(), e.getValue()));
        System.out.println("skipped " + skipped);
    }
}
```

## Explanation
`NumberFormatException` is a subclass of `IllegalArgumentException`, so one `catch` handles both bad numbers and wrong field counts. `groupingBy` + `summingDouble` builds the totals; sorting entries by value (reversed) then key gives the required order.

## Hints
1. Split each line with `line.split(",")` and check `parts.length == 3`.
2. `Double.parseDouble` throws `NumberFormatException` for invalid amounts: catch it and count.
3. `Collectors.groupingBy(Order::customer, Collectors.summingDouble(Order::amount))`, then sort the entries.

## Tests
```test name="Totals"
@@stdin
Ada,book,12.50
Linus,laptop,999.00
Ada,pen,1.50
Grace,book,15.00
Linus,mouse,25.00
broken line
Ada,gift,abc
@@expect
Linus 1024.00
Grace 15.00
Ada 14.00
skipped 2
```
```test name="Tie" hidden
@@stdin
Bob,x,5.00
Amy,y,5.00
@@expect
Amy 5.00
Bob 5.00
skipped 0
```
