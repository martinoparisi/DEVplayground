## Bean Validation

Input arriving from clients must be validated. Spring uses **Jakarta Bean Validation**: annotate fields with constraints and put `@Valid` on the controller parameter. Invalid requests never reach your service; Spring responds with 400 Bad Request.

```java norun
record NewUser(
    @NotBlank @Size(max = 50) String name,
    @Email @NotBlank String email,
    @Min(13) int age
) {}

@PostMapping("/users")
ResponseEntity<User> create(@Valid @RequestBody NewUser request) { … }
```

## Centralised error handling

A `@RestControllerAdvice` turns exceptions into consistent JSON errors for every controller, instead of try/catch everywhere:

```java norun
@RestControllerAdvice
class ApiErrors {
    @ExceptionHandler(MethodArgumentNotValidException.class)
    ResponseEntity<Map<String, String>> invalid(MethodArgumentNotValidException e) {
        Map<String, String> errors = new TreeMap<>();
        e.getBindingResult().getFieldErrors().forEach(f -> errors.put(f.getField(), f.getDefaultMessage()));
        return ResponseEntity.badRequest().body(errors);
    }

    @ExceptionHandler(NoSuchElementException.class)
    ResponseEntity<Map<String, String>> notFound() {
        return ResponseEntity.status(404).body(Map.of("error", "not found"));
    }
}
```

## How validators read annotations

Validation frameworks inspect fields (or record components) and their annotations at runtime:

```java
import java.lang.annotation.*;
import java.lang.reflect.RecordComponent;
import java.util.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME) @interface NotBlank {}
    @Retention(RetentionPolicy.RUNTIME) @interface Min { int value(); }

    record NewUser(@NotBlank String name, @Min(13) int age) {}

    static Map<String, String> validate(Record object) throws Exception {
        Map<String, String> errors = new TreeMap<>();
        for (RecordComponent component : object.getClass().getRecordComponents()) {
            Object value = component.getAccessor().invoke(object);
            if (component.isAnnotationPresent(NotBlank.class) && (value == null || value.toString().isBlank()))
                errors.put(component.getName(), "must not be blank");
            Min min = component.getAnnotation(Min.class);
            if (min != null && ((Number) value).intValue() < min.value())
                errors.put(component.getName(), "must be at least " + min.value());
        }
        return errors;
    }

    public static void main(String[] args) throws Exception {
        System.out.println(validate(new NewUser("Ada", 36)));
        System.out.println(validate(new NewUser(" ", 9)));
    }
}
```

## Creating and running a real project

Spring Initializr (start.spring.io or your IDE) generates a project with the dependencies you choose: *Spring Web*, *Spring Data JPA*, *Validation*, a database driver. Building needs Maven or Gradle and the internet the first time:

```bash norun
curl https://start.spring.io/starter.zip -d dependencies=web,data-jpa,validation,h2 -d javaVersion=21 -o demo.zip
unzip demo.zip -d demo && cd demo
./mvnw spring-boot:run          # starts on http://localhost:8080
./mvnw test
./mvnw package                  # target/demo-0.0.1-SNAPSHOT.jar, run with java -jar
```

Configuration lives in `application.properties`/`.yml` (`server.port=9090`, `spring.datasource.url=…`) and can be overridden by environment variables (`SERVER_PORT=9090`), which is how containers configure Spring apps.

```quiz id=sb-val-q1 type=single skill=sb-validation
? A request body violates `@Min(13)` on a `@Valid` parameter. What does the client get by default?
+ 400 Bad Request
- 500 Internal Server Error
- 200 with the invalid data saved
- 404 Not Found
> Validation failures happen before your method runs and map to 400.
```

```quiz id=sb-val-q2 type=truefalse skill=sb-validation
? An environment variable `SERVER_PORT=9090` overrides `server.port` from application.properties.
= true
> Spring's relaxed binding maps environment variables onto properties, with higher precedence.
```

```exercise
sb-ex-validation
```

> [!SUMMARY]
> - Constraint annotations + `@Valid` reject bad input with 400 before your code runs.
> - `@RestControllerAdvice` + `@ExceptionHandler` centralise error responses.
> - Initializr + Maven/Gradle create and run projects; configuration comes from properties and environment variables.
