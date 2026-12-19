## Classes and encapsulation

Java is object-oriented: you model a problem with **classes** whose objects hold state (fields) and behaviour (methods). Fields are usually `private`, and public methods keep them consistent — this is **encapsulation**.

```java
public class Main {
    static class BankAccount {
        private final String owner;
        private long balanceCents;

        BankAccount(String owner, long initialCents) {
            if (initialCents < 0) throw new IllegalArgumentException("negative balance");
            this.owner = owner;
            this.balanceCents = initialCents;
        }

        void deposit(long cents) {
            if (cents <= 0) throw new IllegalArgumentException("deposit must be positive");
            balanceCents += cents;
        }

        boolean withdraw(long cents) {
            if (cents > balanceCents) return false;
            balanceCents -= cents;
            return true;
        }

        @Override
        public String toString() {
            return String.format("%s: %d.%02d EUR", owner, balanceCents / 100, balanceCents % 100);
        }
    }

    public static void main(String[] args) {
        BankAccount account = new BankAccount("Ada", 10_000);
        account.deposit(2_550);
        System.out.println(account.withdraw(50_000) + " " + account);
    }
}
```

- `final` fields can be assigned once (in the constructor).
- `this.owner` refers to the field when a parameter has the same name.
- Overriding `toString()` controls how the object prints.

## Interfaces and polymorphism

An **interface** declares what an object can do, not how. Code written against the interface works with every implementation:

```java
import java.util.List;

public class Main {
    interface Shape {
        double area();
        default String describe() { return getClass().getSimpleName() + " " + String.format("%.2f", area()); }
    }

    record Circle(double radius) implements Shape {
        public double area() { return Math.PI * radius * radius; }
    }

    record Rectangle(double width, double height) implements Shape {
        public double area() { return width * height; }
    }

    public static void main(String[] args) {
        List<Shape> shapes = List.of(new Circle(1), new Rectangle(2, 3));
        double total = 0;
        for (Shape s : shapes) {
            System.out.println(s.describe());
            total += s.area();
        }
        System.out.printf("total %.2f%n", total);
    }
}
```

## Records

A **record** is a concise, immutable data class: `record Circle(double radius)` creates the field, constructor, accessor `radius()`, `equals`, `hashCode` and `toString`. Use records for values (points, money, DTOs) and classes for objects with changing state.

```quiz id=java-oop-q1 type=predict skill=java-oop lang=java
? What does this print?
~~~
public class Main {
    record Point(int x, int y) {
        Point move(int dx) { return new Point(x + dx, y); }
    }
    public static void main(String[] args) {
        Point a = new Point(1, 2);
        Point b = a.move(3);
        System.out.println(a + " " + b.x() + " " + a.equals(new Point(1, 2)));
    }
}
~~~
= Point[x=1, y=2] 4 true
> Records are immutable: `move` returns a new point; equality compares the components.
```

```quiz id=java-oop-q2 type=single skill=java-oop
? Why are fields usually `private`?
+ So that only the class's own methods can change them and keep the object valid
- Private fields are faster to access
- Java requires all fields to be private
> Encapsulation protects invariants such as "balance is never negative".
```

```exercise
java-ex-bank
```

> [!SUMMARY]
> - Classes encapsulate state behind methods; validate in constructors.
> - Interfaces define capabilities; polymorphism lets one loop handle many types.
> - Records are the concise way to write immutable data classes.
