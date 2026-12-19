## Controllers map HTTP to methods

A `@RestController` declares endpoints with mapping annotations. Spring parses the request, converts path variables, query parameters and JSON bodies to Java types, calls your method, and serializes the return value to JSON.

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

## Under the hood: annotations + reflection

The dispatcher scans controller methods for mapping annotations, turns `/books/{id}` into a pattern, and when a request arrives it finds the matching method and invokes it with converted arguments. Custom annotations and reflection let you build the same thing:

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

`@Retention(RUNTIME)` keeps annotations available to reflection at runtime — exactly what Spring relies on.

## Status codes

Return `ResponseEntity` when the status matters: `ok(body)` 200, `created(uri).body(b)` 201, `noContent()` 204, `badRequest()` 400, `notFound()` 404. Throwing `ResponseStatusException(HttpStatus.CONFLICT, "…")` also works for quick cases.

```quiz id=sb-web-q1 type=single skill=sb-web
? Which annotation binds `{id}` in `@GetMapping("/orders/{id}")` to a parameter?
+ `@PathVariable`
- `@RequestParam`
- `@RequestBody`
- `@Value`
> Path segments use @PathVariable; query strings use @RequestParam.
```

```quiz id=sb-web-q2 type=single skill=sb-web
? A POST creates a resource. Which response is most appropriate?
+ 201 Created with a Location header
- 200 OK with an empty body
- 204 No Content
- 302 Found
> 201 + Location tells the client where the new resource lives.
```

```exercise
sb-ex-router
```

> [!SUMMARY]
> - `@RestController` + `@GetMapping`/`@PostMapping`… map requests to methods.
> - `@PathVariable`, `@RequestParam`, `@RequestBody` bind request data; `ResponseEntity` sets status and headers.
> - Spring finds handlers through runtime annotations and reflection.
