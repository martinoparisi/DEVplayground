## Bean Validation

L'input che arriva dai client va validato. Spring usa **Jakarta Bean Validation**: annota i campi con i vincoli e metti `@Valid` sul parametro del controller. Le richieste non valide non arrivano mai al tuo service; Spring risponde con 400 Bad Request.

```java norun
record NewUser(
    @NotBlank @Size(max = 50) String name,
    @Email @NotBlank String email,
    @Min(13) int age
) {}

@PostMapping("/users")
ResponseEntity<User> create(@Valid @RequestBody NewUser request) { … }
```

## Gestione centralizzata degli errori

Un `@RestControllerAdvice` trasforma le eccezioni in errori JSON coerenti per ogni controller, invece di try/catch ovunque:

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

## Come i validatori leggono le annotazioni

I framework di validazione esaminano a runtime i campi (o i componenti dei record) e le loro annotazioni:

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

## Creare ed eseguire un progetto vero

Spring Initializr (start.spring.io o il tuo IDE) genera un progetto con le dipendenze che scegli: *Spring Web*, *Spring Data JPA*, *Validation*, un driver del database. La build richiede Maven o Gradle e internet la prima volta:

```bash norun
curl https://start.spring.io/starter.zip -d dependencies=web,data-jpa,validation,h2 -d javaVersion=21 -o demo.zip
unzip demo.zip -d demo && cd demo
./mvnw spring-boot:run          # starts on http://localhost:8080
./mvnw test
./mvnw package                  # target/demo-0.0.1-SNAPSHOT.jar, run with java -jar
```

La configurazione sta in `application.properties`/`.yml` (`server.port=9090`, `spring.datasource.url=…`) e si può sovrascrivere con le variabili d'ambiente (`SERVER_PORT=9090`), che è il modo in cui i container configurano le app Spring.

```quiz id=sb-val-q1 type=single skill=sb-validation
? Il corpo di una richiesta viola `@Min(13)` su un parametro `@Valid`. Che cosa riceve il client per default?
+ 400 Bad Request
- 500 Internal Server Error
- 200 con i dati non validi salvati
- 404 Not Found
> I fallimenti di validazione avvengono prima che venga eseguito il tuo metodo e corrispondono a 400.
```

```quiz id=sb-val-q2 type=truefalse skill=sb-validation
? Una variabile d'ambiente `SERVER_PORT=9090` sovrascrive `server.port` di application.properties.
= true
> Il relaxed binding di Spring associa le variabili d'ambiente alle proprietà, con precedenza più alta.
```

```exercise
sb-ex-validation
```

> [!SUMMARY]
> - Annotazioni di vincolo + `@Valid` rifiutano l'input non valido con un 400 prima che venga eseguito il tuo codice.
> - `@RestControllerAdvice` + `@ExceptionHandler` centralizzano le risposte d'errore.
> - Initializr + Maven/Gradle creano ed eseguono i progetti; la configurazione arriva da proprietà e variabili d'ambiente.
