---
id: sb-ex-router
title: Annotation-driven routing
kind: write
difficulty: advanced
runtime: java
lesson: sb-web
skills: sb-web
---
## Description
Implement `Dispatcher.handle(String method, String path)` for controllers annotated with `@Mapping(method = "GET", path = "/books/{id}")`:

- find the controller method whose HTTP method matches and whose path pattern matches the request path; `{name}` matches one path segment;
- call it with the captured values in order; parameters declared as `long` receive `Long.parseLong(value)`, `String` parameters the raw value;
- return `"<status> <body>"`: `200` with the method's return value; `404 Not Found` when no path matches; `405 Method Not Allowed` when the path matches but the method doesn't; `400 Bad Request` when a `long` parameter isn't a number.

Standard input contains one request per line (`GET /books/2`).

## Objective
Use runtime annotations and reflection to dispatch requests like Spring MVC.

## Starter
```java file=Main.java
import java.lang.annotation.*;
import java.lang.reflect.Method;
import java.util.*;
import java.util.regex.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME) @Target(ElementType.METHOD)
    @interface Mapping { String method(); String path(); }

    static class BookController {
        private final Map<Long, String> books = new TreeMap<>(Map.of(1L, "Dune", 2L, "Emma"));
        @Mapping(method = "GET", path = "/books") public String list() { return books.values().toString(); }
        @Mapping(method = "GET", path = "/books/{id}") public String one(long id) { return books.getOrDefault(id, "none"); }
        @Mapping(method = "DELETE", path = "/books/{id}") public String delete(long id) { return books.remove(id) == null ? "none" : "deleted"; }
        @Mapping(method = "GET", path = "/authors/{name}/books") public String byAuthor(String name) { return "books by " + name; }
    }

    static class Dispatcher {
        private final Object controller;
        Dispatcher(Object controller) { this.controller = controller; }

        String handle(String method, String path) throws Exception {
            return "404 Not Found";
        }
    }

    public static void main(String[] args) throws Exception {
        Dispatcher dispatcher = new Dispatcher(new BookController());
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) System.out.println(dispatcher.handle(in.next(), in.next()));
    }
}
```

## Solution
```java file=Main.java
import java.lang.annotation.*;
import java.lang.reflect.Method;
import java.util.*;
import java.util.regex.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME) @Target(ElementType.METHOD)
    @interface Mapping { String method(); String path(); }

    static class BookController {
        private final Map<Long, String> books = new TreeMap<>(Map.of(1L, "Dune", 2L, "Emma"));
        @Mapping(method = "GET", path = "/books") public String list() { return books.values().toString(); }
        @Mapping(method = "GET", path = "/books/{id}") public String one(long id) { return books.getOrDefault(id, "none"); }
        @Mapping(method = "DELETE", path = "/books/{id}") public String delete(long id) { return books.remove(id) == null ? "none" : "deleted"; }
        @Mapping(method = "GET", path = "/authors/{name}/books") public String byAuthor(String name) { return "books by " + name; }
    }

    static class Dispatcher {
        private final Object controller;
        Dispatcher(Object controller) { this.controller = controller; }

        String handle(String method, String path) throws Exception {
            boolean pathMatched = false;
            for (Method m : controller.getClass().getDeclaredMethods()) {
                Mapping mapping = m.getAnnotation(Mapping.class);
                if (mapping == null) continue;
                Matcher matcher = Pattern.compile(mapping.path().replaceAll("\\{\\w+}", "([^/]+)")).matcher(path);
                if (!matcher.matches()) continue;
                pathMatched = true;
                if (!mapping.method().equals(method)) continue;
                Class<?>[] types = m.getParameterTypes();
                Object[] args = new Object[types.length];
                for (int i = 0; i < types.length; i++) {
                    String raw = matcher.group(i + 1);
                    if (types[i] == long.class) {
                        try { args[i] = Long.parseLong(raw); } catch (NumberFormatException e) { return "400 Bad Request"; }
                    } else {
                        args[i] = raw;
                    }
                }
                return "200 " + m.invoke(controller, args);
            }
            return pathMatched ? "405 Method Not Allowed" : "404 Not Found";
        }
    }

    public static void main(String[] args) throws Exception {
        Dispatcher dispatcher = new Dispatcher(new BookController());
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) System.out.println(dispatcher.handle(in.next(), in.next()));
    }
}
```

## Explanation
Each mapping's path becomes a regular expression with one capture group per `{variable}`. Remembering whether any path matched distinguishes 404 (no such resource) from 405 (resource exists, wrong method). Parameter types drive conversion, just like Spring's argument resolvers.

## Hints
1. Turn `/books/{id}` into the regex `/books/([^/]+)` with `replaceAll("\\{\\w+}", "([^/]+)")`.
2. Track whether some path matched to return 405 instead of 404.
3. Convert arguments by `getParameterTypes()`; catch `NumberFormatException` for 400.

## Tests
```test name="Routing"
@@stdin
GET /books
GET /books/2
DELETE /books/2
GET /books/2
GET /authors/austen/books
@@expect
200 [Dune, Emma]
200 Emma
200 deleted
200 none
200 books by austen
```
```test name="Errors"
@@stdin
POST /books
GET /books/abc
GET /magazines
@@expect
405 Method Not Allowed
400 Bad Request
404 Not Found
```
