## Entities and repositories

Spring Data JPA maps Java classes (**entities**) to database tables and generates the data-access code for you. You declare an interface; Spring implements it at startup.

```java norun
@Entity
class Book {
    @Id @GeneratedValue Long id;
    String title;
    String author;
    int year;
}

interface BookRepository extends JpaRepository<Book, Long> {
    List<Book> findByAuthorOrderByYearDesc(String author);        // query derived from the method name
    Optional<Book> findFirstByTitleIgnoreCase(String title);
    Page<Book> findByYearGreaterThan(int year, Pageable pageable);
    @Query("select b from Book b where b.title like %:word%")
    List<Book> search(@Param("word") String word);
}
```

`JpaRepository` already provides `save`, `findById` (returning `Optional`), `findAll(Sort)`, `findAll(Pageable)`, `deleteById`, `count`… Derived queries read like English: `findBy` + property + operator (`GreaterThan`, `Containing`, `IgnoreCase`) + `OrderBy…`.

## The same contract in memory

A repository is a collection-like abstraction over storage. Here is an in-memory version with the same shapes: `Optional` for "maybe absent", sorting, and paging.

```java
import java.util.*;
import java.util.stream.*;

public class Main {
    record Book(long id, String title, String author, int year) {}

    static class BookRepository {
        private final Map<Long, Book> rows = new LinkedHashMap<>();
        private long nextId = 1;

        Book save(String title, String author, int year) {
            Book book = new Book(nextId++, title, author, year);
            rows.put(book.id(), book);
            return book;
        }
        Optional<Book> findById(long id) { return Optional.ofNullable(rows.get(id)); }
        List<Book> findByAuthorOrderByYearDesc(String author) {
            return rows.values().stream().filter(b -> b.author().equals(author))
                .sorted(Comparator.comparingInt(Book::year).reversed()).toList();
        }
        List<Book> findPage(int page, int size, Comparator<Book> sort) {
            return rows.values().stream().sorted(sort).skip((long) page * size).limit(size).toList();
        }
    }

    public static void main(String[] args) {
        BookRepository repo = new BookRepository();
        repo.save("Emma", "Austen", 1815);
        repo.save("Persuasion", "Austen", 1817);
        repo.save("Dune", "Herbert", 1965);
        repo.save("Neuromancer", "Gibson", 1984);

        System.out.println(repo.findById(3).map(Book::title).orElse("missing"));
        System.out.println(repo.findById(99).map(Book::title).orElse("missing"));
        System.out.println(repo.findByAuthorOrderByYearDesc("Austen").stream().map(Book::title).toList());
        System.out.println(repo.findPage(1, 2, Comparator.comparing(Book::title)).stream().map(Book::title).toList());
    }
}
```

## Transactions

Service methods that change several rows are annotated `@Transactional`: either everything commits, or (on an exception) everything rolls back. Keep transactions in the service layer, not in controllers.

```quiz id=sb-data-q1 type=single skill=sb-data
? What does `findById` return in Spring Data?
+ `Optional<T>`
- `T` or null
- `List<T>`
- `Page<T>`
> Optional forces callers to handle the "not found" case.
```

```quiz id=sb-data-q2 type=single skill=sb-data
? Which derived query method finds books with more than a given number of pages, ordered by title?
+ `findByPagesGreaterThanOrderByTitleAsc(int pages)`
- `findAllPagesOrderTitle(int pages)`
- `queryBooksWherePages(int pages)`
- `getByTitleAndPages(int pages)`
> findBy + Property + Operator + OrderBy + Property + Direction.
```

```exercise
sb-ex-repository
```

> [!SUMMARY]
> - Entities map to tables; repository interfaces get implemented by Spring Data.
> - Derived query names (`findByAuthorOrderByYearDesc`) and `@Query` cover most queries.
> - `Optional`, `Sort` and `Pageable` are the standard contracts; `@Transactional` groups changes.
