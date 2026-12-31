## Classi e incapsulamento

Java è orientato agli oggetti: modelli un problema con delle **classi** i cui oggetti contengono uno stato (campi) e un comportamento (metodi). I campi di solito sono `private`, e i metodi pubblici li mantengono coerenti — questo è l'**incapsulamento**.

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

- I campi `final` si possono assegnare una sola volta (nel costruttore).
- `this.owner` si riferisce al campo quando un parametro ha lo stesso nome.
- Ridefinire `toString()` controlla come viene stampato l'oggetto.

## Interface e polimorfismo

Un'**interface** dichiara che cosa sa fare un oggetto, non come. Il codice scritto in base all'interface funziona con ogni implementazione:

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

## Record

Un **record** è una classe dati concisa e immutabile: `record Circle(double radius)` crea il campo, il costruttore, l'accessor `radius()`, `equals`, `hashCode` e `toString`. Usa i record per i valori (punti, importi, DTO) e le classi per gli oggetti con uno stato che cambia.

```quiz id=java-oop-q1 type=predict skill=java-oop lang=java
? Che cosa stampa?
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
> I record sono immutabili: `move` restituisce un nuovo punto; l'uguaglianza confronta i componenti.
```

```quiz id=java-oop-q2 type=single skill=java-oop
? Perché i campi di solito sono `private`?
+ Così solo i metodi della classe stessa possono cambiarli e mantenere valido l'oggetto
- I campi privati sono più veloci da leggere
- Java richiede che tutti i campi siano privati
> L'incapsulamento protegge invarianti come «il saldo non è mai negativo».
```

```exercise
java-ex-bank
```

> [!SUMMARY]
> - Le classi incapsulano lo stato dietro i metodi; valida nei costruttori.
> - Le interface definiscono capacità; il polimorfismo permette a un solo ciclo di gestire molti tipi.
> - I record sono il modo conciso di scrivere classi dati immutabili.
