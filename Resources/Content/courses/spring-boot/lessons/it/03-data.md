## Entità e repository

Spring Data JPA associa classi Java (**entità**) alle tabelle del database e genera per te il codice di accesso ai dati. Tu dichiari un'interface; Spring la implementa all'avvio.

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

`JpaRepository` fornisce già `save`, `findById` (che restituisce un `Optional`), `findAll(Sort)`, `findAll(Pageable)`, `deleteById`, `count`… Le query derivate si leggono come l'inglese: `findBy` + proprietà + operatore (`GreaterThan`, `Containing`, `IgnoreCase`) + `OrderBy…`.

## Lo stesso contratto in memoria

Un repository è un'astrazione simile a una collezione sopra l'archiviazione. Ecco una versione in memoria con le stesse forme: `Optional` per «forse assente», ordinamento e paginazione.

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

## Transazioni

I metodi dei service che cambiano più righe sono annotati con `@Transactional`: o viene confermato tutto, oppure (in caso di eccezione) viene annullato tutto. Tieni le transazioni nello strato dei service, non nei controller.

```quiz id=sb-data-q1 type=single skill=sb-data
? Che cosa restituisce `findById` in Spring Data?
+ `Optional<T>`
- `T` oppure null
- `List<T>`
- `Page<T>`
> Optional obbliga chi chiama a gestire il caso «non trovato».
```

```quiz id=sb-data-q2 type=single skill=sb-data
? Quale metodo di query derivata trova i libri con più di un certo numero di pagine, ordinati per titolo?
+ `findByPagesGreaterThanOrderByTitleAsc(int pages)`
- `findAllPagesOrderTitle(int pages)`
- `queryBooksWherePages(int pages)`
- `getByTitleAndPages(int pages)`
> findBy + Proprietà + Operatore + OrderBy + Proprietà + Direzione.
```

```exercise
sb-ex-repository
```

> [!SUMMARY]
> - Le entità corrispondono alle tabelle; le interface dei repository vengono implementate da Spring Data.
> - I nomi delle query derivate (`findByAuthorOrderByYearDesc`) e `@Query` coprono la maggior parte delle query.
> - `Optional`, `Sort` e `Pageable` sono i contratti standard; `@Transactional` raggruppa le modifiche.
