## Il framework delle collezioni

`java.util` fornisce interface con diverse implementazioni. Dichiara le variabili con il tipo dell'interface e scegli l'implementazione una volta sola:

| Interface | Implementazione | Caratteristiche |
|-----------|---------------|-----------------|
| `List<E>` | `ArrayList` | ordinata, indicizzata, duplicati ammessi |
| `Set<E>` | `HashSet` / `TreeSet` | niente duplicati; TreeSet li tiene ordinati |
| `Map<K,V>` | `HashMap` / `TreeMap` / `LinkedHashMap` | chiave → valore; Tree ordina le chiavi, Linked mantiene l'ordine di inserimento |
| `Deque<E>` | `ArrayDeque` | pila e coda |

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<String> names = new ArrayList<>(List.of("Linus", "Ada", "Grace"));
        names.add("Alan");
        Collections.sort(names);
        System.out.println(names + " size=" + names.size() + " first=" + names.get(0));

        Set<Integer> unique = new TreeSet<>(List.of(5, 3, 5, 1, 3));
        System.out.println(unique);

        Map<String, Integer> stock = new TreeMap<>();
        stock.put("apple", 3);
        stock.merge("apple", 2, Integer::sum);     // add to the existing value
        stock.putIfAbsent("pear", 0);
        for (Map.Entry<String, Integer> e : stock.entrySet()) {
            System.out.println(e.getKey() + " -> " + e.getValue());
        }
        System.out.println(stock.getOrDefault("kiwi", -1));
    }
}
```

## Generics

Il `<String>` di `List<String>` è un **argomento di tipo**: il compilatore verifica che tu inserisca solo stringhe e ti permette di estrarre stringhe senza conversioni. Puoi scrivere classi e metodi generici tuoi:

```java
import java.util.*;

public class Main {
    record Pair<A, B>(A first, B second) {}

    static <T extends Comparable<T>> T max(List<T> items) {
        T best = items.get(0);
        for (T item : items) if (item.compareTo(best) > 0) best = item;
        return best;
    }

    public static void main(String[] args) {
        Pair<String, Integer> p = new Pair<>("age", 36);
        System.out.println(p.first() + "=" + p.second());
        System.out.println(max(List.of(3, 9, 4)) + " " + max(List.of("pear", "apple", "zucchini")));
    }
}
```

`<T extends Comparable<T>>` limita `T` ai tipi che si possono confrontare — così `compareTo` è disponibile.

> [!MISTAKE] `List.of` è immutabile
> `List.of(...)` e `Map.of(...)` creano collezioni non modificabili: `add` lancia `UnsupportedOperationException`. Racchiudile in `new ArrayList<>(...)` quando devi cambiarle.

```quiz id=java-coll-q1 type=predict skill=java-collections lang=java
? Che cosa stampa?
~~~
import java.util.*;
public class Main {
    public static void main(String[] args) {
        Map<Character, Integer> counts = new TreeMap<>();
        for (char c : "mississippi".toCharArray()) counts.merge(c, 1, Integer::sum);
        System.out.println(counts);
    }
}
~~~
= {i=4, m=1, p=2, s=4}
> `merge` aggiunge 1 al conteggio esistente; TreeMap stampa le chiavi in ordine.
```

```quiz id=java-coll-q2 type=single skill=java-collections
? Devi togliere i duplicati da una lista di parole e stamparle in ordine alfabetico. Quale collezione è più adatta?
+ `TreeSet<String>`
- `ArrayList<String>`
- `HashMap<String, String>`
- `ArrayDeque<String>`
> Un TreeSet rifiuta i duplicati e tiene gli elementi ordinati.
```

```exercise
java-ex-inventory
```

> [!SUMMARY]
> - Programma in base alle interface (`List`, `Set`, `Map`) e scegli le implementazioni con consapevolezza.
> - I generics danno sicurezza dei tipi in compilazione senza conversioni.
> - `merge`, `getOrDefault` e `putIfAbsent` rendono concisi gli aggiornamenti delle map.
