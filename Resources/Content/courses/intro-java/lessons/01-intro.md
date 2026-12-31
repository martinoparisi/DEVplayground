## Everything lives in a class

Java code is organised in **classes**. A runnable program needs a class with a `main` method. With a modern JDK you can run a single source file directly — Dev Playground does exactly that (`java Main.java`), compiling it in memory first.

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Hello from Java!");
    }
}
```

- `public class Main` — the class name must match the file name (`Main.java`).
- `public static void main(String[] args)` — the entry point: `static` means it belongs to the class, not to an object; `void` means it returns nothing.
- `System.out.println` prints a line.

## Types

Java is statically typed. Primitive types (`int`, `long`, `double`, `boolean`, `char`) hold values directly; everything else — including `String` and arrays — is an object.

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

String concatenation with `+` converts numbers automatically. Compare strings with `.equals()`, never `==` (which compares object identity).

```quiz id=java-intro-q1 type=predict skill=java-basics lang=java
? What does this print?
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
> `+` is evaluated left to right: once a String is involved it concatenates; before that, numbers add.
```

## Methods

Static methods are Java's functions. Parameters and return values are typed:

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

## Errors at compile time

Type mistakes are caught before running:

```java error
public class Main {
    public static void main(String[] args) {
        int count = "three";
        System.out.println(count);
    }
}
```

`incompatible types: String cannot be converted to int` — Java's compiler is strict, which catches whole classes of bugs early.

```quiz id=java-intro-q2 type=single skill=java-basics
? How should you compare two Strings' contents in Java?
+ `a.equals(b)`
- `a == b`
- `a === b`
> `==` compares references; two equal strings can be different objects.
```

```quiz id=java-intro-q3 type=truefalse skill=java-basics
? In Java a method must declare the type of value it returns (or `void`).
= true
> Return types are part of every method signature.
```

```exercise
java-ex-max
```

> [!SUMMARY]
> - Java programs are classes; execution starts in `public static void main(String[] args)`.
> - Static types: primitives and objects (`String`, arrays). Compare strings with `.equals`.
> - Static methods with typed parameters and returns; the compiler catches type errors.
