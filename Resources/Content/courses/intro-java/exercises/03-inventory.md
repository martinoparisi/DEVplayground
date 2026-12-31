---
id: java-ex-inventory
title: Inventory with a Map
kind: write
difficulty: intermediate
runtime: java
lesson: java-collections
skills: java-collections
---
## Description
Read commands until the input ends:

- `add ITEM QTY` — increases the stock of ITEM;
- `remove ITEM QTY` — decreases it, but never below zero (if there isn't enough, remove what there is);
- `report` — prints every item with a positive stock in alphabetical order as `item: qty`, then `---`.

## Objective
Use a `TreeMap`, `merge` and `getOrDefault`.

## Starter
```java file=Main.java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) {
            String command = in.next();
            System.out.println(command);
        }
    }
}
```

## Solution
```java file=Main.java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Map<String, Integer> stock = new TreeMap<>();
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) {
            String command = in.next();
            switch (command) {
                case "add" -> stock.merge(in.next(), in.nextInt(), Integer::sum);
                case "remove" -> {
                    String item = in.next();
                    int qty = in.nextInt();
                    stock.put(item, Math.max(0, stock.getOrDefault(item, 0) - qty));
                }
                case "report" -> {
                    stock.forEach((item, qty) -> { if (qty > 0) System.out.println(item + ": " + qty); });
                    System.out.println("---");
                }
                default -> System.out.println("unknown " + command);
            }
        }
    }
}
```

## Explanation
A `TreeMap` keeps keys sorted, so the report needs no extra sorting. `merge(item, qty, Integer::sum)` inserts or adds in one call; `getOrDefault` handles items never added.

## Hints
1. `Map<String, Integer> stock = new TreeMap<>();`
2. `stock.merge(item, qty, Integer::sum)` for `add`.
3. Clamp with `Math.max(0, current - qty)` for `remove`; skip zero entries in the report.

## Tests
```test name="Add, remove, report"
@@stdin
add pear 3
add apple 5
remove apple 2
add pear 1
report
remove pear 10
report
@@expect
apple: 3
pear: 4
---
apple: 3
---
```
```test name="Unknown item" hidden
@@stdin
remove kiwi 2
report
@@expect
---
```
