## The collections framework

`java.util` provides interfaces with several implementations. Declare variables with the interface type and pick the implementation once:

| Interface | Implementation | Characteristics |
|-----------|---------------|-----------------|
| `List<E>` | `ArrayList` | ordered, indexed, duplicates allowed |
| `Set<E>` | `HashSet` / `TreeSet` | no duplicates; TreeSet keeps them sorted |
| `Map<K,V>` | `HashMap` / `TreeMap` / `LinkedHashMap` | key → value; Tree sorts keys, Linked keeps insertion order |
| `Deque<E>` | `ArrayDeque` | stack and queue |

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

The `<String>` in `List<String>` is a **type argument**: the compiler checks you only put strings in and lets you take strings out without casts. You can write your own generic classes and methods:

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

`<T extends Comparable<T>>` restricts `T` to types that can be compared — so `compareTo` is available.

> [!MISTAKE] `List.of` is immutable
> `List.of(...)` and `Map.of(...)` create unmodifiable collections: `add` throws `UnsupportedOperationException`. Wrap them in `new ArrayList<>(...)` when you need to change them.

```quiz id=java-coll-q1 type=predict skill=java-collections lang=java
? What does this print?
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
> `merge` adds 1 to the existing count; TreeMap prints keys in sorted order.
```

```quiz id=java-coll-q2 type=single skill=java-collections
? You need to remove duplicates from a list of words and print them alphabetically. Which collection fits best?
+ `TreeSet<String>`
- `ArrayList<String>`
- `HashMap<String, String>`
- `ArrayDeque<String>`
> A TreeSet rejects duplicates and keeps elements sorted.
```

```exercise
java-ex-inventory
```

> [!SUMMARY]
> - Program to interfaces (`List`, `Set`, `Map`) and choose implementations deliberately.
> - Generics give compile-time type safety without casts.
> - `merge`, `getOrDefault` and `putIfAbsent` make map updates concise.
