---
id: java-ex-max
title: Largest and average
kind: write
difficulty: beginner
runtime: java
lesson: java-intro
skills: java-basics
---
## Description
Implement two static methods in `Main`:

- `static int max(int[] values)` — the largest value (assume at least one element);
- `static double average(int[] values)` — the arithmetic mean.

`main` already calls them; don't change it.

## Objective
Write typed static methods with loops over arrays.

## Starter
```java file=Main.java
public class Main {
    static int max(int[] values) {
        return 0;
    }

    static double average(int[] values) {
        return 0;
    }

    public static void main(String[] args) {
        int[] data = {4, 9, 2, 7};
        System.out.println(max(data));
        System.out.printf("%.2f%n", average(data));
        System.out.println(max(new int[] {-3, -1, -8}));
    }
}
```

## Solution
```java file=Main.java
public class Main {
    static int max(int[] values) {
        int best = values[0];
        for (int v : values) {
            if (v > best) best = v;
        }
        return best;
    }

    static double average(int[] values) {
        long sum = 0;
        for (int v : values) sum += v;
        return (double) sum / values.length;
    }

    public static void main(String[] args) {
        int[] data = {4, 9, 2, 7};
        System.out.println(max(data));
        System.out.printf("%.2f%n", average(data));
        System.out.println(max(new int[] {-3, -1, -8}));
    }
}
```

## Explanation
Starting `best` at the first element (not 0) handles all-negative arrays. Casting to `double` before dividing avoids integer division.

## Hints
1. Initialise the maximum with `values[0]`, not `0`.
2. The enhanced for loop `for (int v : values)` visits every element.
3. `(double) sum / values.length` gives a real-valued average.

## Tests
```test name="Output"
9
5.50
-1
```
