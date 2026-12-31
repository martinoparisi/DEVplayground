## I controller associano HTTP ai metodi

Un `@RestController` dichiara gli endpoint con le annotazioni di mapping. Spring analizza la richiesta, converte variabili di percorso, parametri di query e corpi JSON in tipi Java, chiama il tuo metodo e serializza il valore restituito in JSON.

```java norun
@RestController
@RequestMapping("/api/books")
class BookController {
    private final BookService books;
    BookController(BookService books) { this.books = books; }

    @GetMapping
    List<Book> list(@RequestParam(defaultValue = "") String q) { return books.search(q); }

    @GetMapping("/{id}")
    ResponseEntity<Book> get(@PathVariable long id) {
        return books.find(id).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    ResponseEntity<Book> create(@Valid @RequestBody NewBook request) {
        Book saved = books.create(request);
        return ResponseEntity.created(URI.create("/api/books/" + saved.id())).body(saved);
    }
}
```

## Sotto il cofano: annotazioni + reflection

Il dispatcher analizza i metodi dei controller in cerca delle annotazioni di mapping, trasforma `/books/{id}` in uno schema e, quando arriva una richiesta, trova il metodo corrispondente e lo invoca con gli argomenti convertiti. Annotazioni personalizzate e reflection permettono di costruire la stessa cosa:

```java
import java.lang.annotation.*;
import java.lang.reflect.Method;
import java.util.*;
import java.util.regex.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME) @Target(ElementType.METHOD)
    @interface Get { String value(); }

    static class BookController {
        @Get("/books") public String list() { return "[\"Dune\", \"Emma\"]"; }
        @Get("/books/{id}") public String one(String id) { return "{\"id\": " + id + "}"; }
    }

    static String dispatch(Object controller, String path) throws Exception {
        for (Method m : controller.getClass().getDeclaredMethods()) {
            Get mapping = m.getAnnotation(Get.class);
            if (mapping == null) continue;
            Pattern pattern = Pattern.compile(mapping.value().replaceAll("\\{\\w+}", "([^/]+)"));
            Matcher matcher = pattern.matcher(path);
            if (!matcher.matches()) continue;
            Object[] args = new Object[matcher.groupCount()];
            for (int i = 0; i < args.length; i++) args[i] = matcher.group(i + 1);
            return "200 " + m.invoke(controller, args);
        }
        return "404 Not Found";
    }

    public static void main(String[] args) throws Exception {
        BookController controller = new BookController();
        for (String path : List.of("/books", "/books/42", "/authors")) System.out.println(path + " -> " + dispatch(controller, path));
    }
}
```

`@Retention(RUNTIME)` mantiene le annotazioni disponibili alla reflection a runtime — esattamente ciò su cui conta Spring.

## Codici di stato

Restituisci `ResponseEntity` quando lo stato conta: `ok(body)` 200, `created(uri).body(b)` 201, `noContent()` 204, `badRequest()` 400, `notFound()` 404. Anche lanciare `ResponseStatusException(HttpStatus.CONFLICT, "…")` funziona per i casi veloci.

```quiz id=sb-web-q1 type=single skill=sb-web
? Quale annotazione lega `{id}` in `@GetMapping("/orders/{id}")` a un parametro?
+ `@PathVariable`
- `@RequestParam`
- `@RequestBody`
- `@Value`
> I segmenti del percorso usano @PathVariable; le query string usano @RequestParam.
```

```quiz id=sb-web-q2 type=single skill=sb-web
? Un POST crea una risorsa. Quale risposta è più appropriata?
+ 201 Created con un header Location
- 200 OK con un corpo vuoto
- 204 No Content
- 302 Found
> 201 + Location dice al client dove si trova la nuova risorsa.
```

```exercise
sb-ex-router
```

> [!SUMMARY]
> - `@RestController` + `@GetMapping`/`@PostMapping`… associano le richieste ai metodi.
> - `@PathVariable`, `@RequestParam`, `@RequestBody` legano i dati della richiesta; `ResponseEntity` imposta stato e header.
> - Spring trova i gestori tramite annotazioni a runtime e reflection.
