---
id: sb-ex-repository
title: A paging repository
kind: write
difficulty: intermediate
runtime: java
lesson: sb-data
skills: sb-data
---
## Description
Complete `ProductRepository` (an in-memory stand-in for a Spring Data repository):

- `save(name, category, price)` assigns ids 1, 2, 3… and returns the product;
- `findById(id)` returns an `Optional`;
- `findByCategory(category)` returns matching products ordered by price ascending;
- `findAll(page, size, sortBy)` returns a `Page` record with the products of that page (0-based), `totalElements` and `totalPages`; `sortBy` is `"name"` or `"price"`.

The program reads commands from standard input; `main` is already written.

## Objective
Implement repository contracts: Optional, derived-query-style finders and paging.

## Starter
```java file=Main.java
import java.util.*;

public class Main {
    record Product(long id, String name, String category, double price) {}
    record Page(List<Product> content, long totalElements, int totalPages) {}

    static class ProductRepository {
        private final List<Product> rows = new ArrayList<>();

        Product save(String name, String category, double price) {
            Product p = new Product(0, name, category, price);
            rows.add(p);
            return p;
        }
        Optional<Product> findById(long id) { return Optional.empty(); }
        List<Product> findByCategory(String category) { return rows; }
        Page findAll(int page, int size, String sortBy) { return new Page(rows, rows.size(), 1); }
    }

    public static void main(String[] args) {
        ProductRepository repo = new ProductRepository();
        repo.save("Mug", "kitchen", 8.5);
        repo.save("Pan", "kitchen", 24.0);
        repo.save("Lamp", "living", 39.9);
        repo.save("Bowl", "kitchen", 6.0);
        repo.save("Rug", "living", 79.0);
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) {
            switch (in.next()) {
                case "find" -> System.out.println(repo.findById(in.nextLong()).map(Product::name).orElse("not found"));
                case "category" -> System.out.println(repo.findByCategory(in.next()).stream().map(Product::name).toList());
                case "page" -> {
                    Page p = repo.findAll(in.nextInt(), in.nextInt(), in.next());
                    System.out.println(p.content().stream().map(Product::name).toList() + " total=" + p.totalElements() + " pages=" + p.totalPages());
                }
                default -> System.out.println("?");
            }
        }
    }
}
```

## Solution
```java file=Main.java
import java.util.*;

public class Main {
    record Product(long id, String name, String category, double price) {}
    record Page(List<Product> content, long totalElements, int totalPages) {}

    static class ProductRepository {
        private final List<Product> rows = new ArrayList<>();
        private long nextId = 1;

        Product save(String name, String category, double price) {
            Product p = new Product(nextId++, name, category, price);
            rows.add(p);
            return p;
        }
        Optional<Product> findById(long id) { return rows.stream().filter(p -> p.id() == id).findFirst(); }
        List<Product> findByCategory(String category) {
            return rows.stream().filter(p -> p.category().equals(category)).sorted(Comparator.comparingDouble(Product::price)).toList();
        }
        Page findAll(int page, int size, String sortBy) {
            Comparator<Product> order = sortBy.equals("price") ? Comparator.comparingDouble(Product::price) : Comparator.comparing(Product::name);
            List<Product> content = rows.stream().sorted(order).skip((long) page * size).limit(size).toList();
            int totalPages = (int) Math.ceil(rows.size() / (double) size);
            return new Page(content, rows.size(), totalPages);
        }
    }

    public static void main(String[] args) {
        ProductRepository repo = new ProductRepository();
        repo.save("Mug", "kitchen", 8.5);
        repo.save("Pan", "kitchen", 24.0);
        repo.save("Lamp", "living", 39.9);
        repo.save("Bowl", "kitchen", 6.0);
        repo.save("Rug", "living", 79.0);
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) {
            switch (in.next()) {
                case "find" -> System.out.println(repo.findById(in.nextLong()).map(Product::name).orElse("not found"));
                case "category" -> System.out.println(repo.findByCategory(in.next()).stream().map(Product::name).toList());
                case "page" -> {
                    Page p = repo.findAll(in.nextInt(), in.nextInt(), in.next());
                    System.out.println(p.content().stream().map(Product::name).toList() + " total=" + p.totalElements() + " pages=" + p.totalPages());
                }
                default -> System.out.println("?");
            }
        }
    }
}
```

## Explanation
Streams express each query declaratively: filter, sort, skip/limit for paging. Returning `Optional` from `findById` makes the "not found" case explicit for callers — the same contracts Spring Data gives you.

## Hints
1. Keep a `nextId` counter in `save`.
2. `findById`: `rows.stream().filter(...).findFirst()`.
3. Paging: sort, `skip((long) page * size)`, `limit(size)`; total pages = `ceil(count / size)`.

## Tests
```test name="Queries"
@@stdin
find 3
find 9
category kitchen
@@expect
Lamp
not found
[Bowl, Mug, Pan]
```
```test name="Paging"
@@stdin
page 0 2 name
page 2 2 name
page 1 3 price
@@expect
[Bowl, Lamp] total=5 pages=3
[Rug] total=5 pages=3
[Lamp, Rug] total=5 pages=2
```
