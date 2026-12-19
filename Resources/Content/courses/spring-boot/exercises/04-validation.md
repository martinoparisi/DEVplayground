---
id: sb-ex-validation
title: Annotation-based validation
kind: write
difficulty: advanced
runtime: java
lesson: sb-validation
skills: sb-validation
---
## Description
Complete `Validator.validate(Record object)` so it checks the constraint annotations on the record's components and returns a `TreeMap` from component name to message (empty when valid):

| Annotation | Rule | Message |
|------------|------|---------|
| `@NotBlank` | not null and not blank | `must not be blank` |
| `@Size(max = N)` | string length ≤ N | `size must be at most N` |
| `@Min(N)` | number ≥ N | `must be at least N` |
| `@Email` | contains exactly one `@` with text before it and a dot after it | `must be a valid email` |

Report only the **first** failing constraint for each component, in the order of the table. Standard input contains `name,email,age` lines; `main` prints the result for each.

## Objective
Read annotations through reflection to validate data, like Bean Validation.

## Starter
```java file=Main.java
import java.lang.annotation.*;
import java.lang.reflect.RecordComponent;
import java.util.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME) @interface NotBlank {}
    @Retention(RetentionPolicy.RUNTIME) @interface Size { int max(); }
    @Retention(RetentionPolicy.RUNTIME) @interface Min { int value(); }
    @Retention(RetentionPolicy.RUNTIME) @interface Email {}

    record NewUser(@NotBlank @Size(max = 10) String name, @NotBlank @Email String email, @Min(13) int age) {}

    static class Validator {
        static Map<String, String> validate(Record object) throws Exception {
            return new TreeMap<>();
        }
    }

    public static void main(String[] args) throws Exception {
        Scanner in = new Scanner(System.in);
        while (in.hasNextLine()) {
            String[] parts = in.nextLine().split(",", -1);
            if (parts.length != 3) continue;
            System.out.println(Validator.validate(new NewUser(parts[0], parts[1], Integer.parseInt(parts[2].trim()))));
        }
    }
}
```

## Solution
```java file=Main.java
import java.lang.annotation.*;
import java.lang.reflect.RecordComponent;
import java.util.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME) @interface NotBlank {}
    @Retention(RetentionPolicy.RUNTIME) @interface Size { int max(); }
    @Retention(RetentionPolicy.RUNTIME) @interface Min { int value(); }
    @Retention(RetentionPolicy.RUNTIME) @interface Email {}

    record NewUser(@NotBlank @Size(max = 10) String name, @NotBlank @Email String email, @Min(13) int age) {}

    static class Validator {
        static Map<String, String> validate(Record object) throws Exception {
            Map<String, String> errors = new TreeMap<>();
            for (RecordComponent c : object.getClass().getRecordComponents()) {
                Object value = c.getAccessor().invoke(object);
                String message = null;
                if (c.isAnnotationPresent(NotBlank.class) && (value == null || value.toString().isBlank())) {
                    message = "must not be blank";
                } else if (c.getAnnotation(Size.class) != null && value != null && value.toString().length() > c.getAnnotation(Size.class).max()) {
                    message = "size must be at most " + c.getAnnotation(Size.class).max();
                } else if (c.getAnnotation(Min.class) != null && value instanceof Number n && n.longValue() < c.getAnnotation(Min.class).value()) {
                    message = "must be at least " + c.getAnnotation(Min.class).value();
                } else if (c.isAnnotationPresent(Email.class) && value != null && !value.toString().matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) {
                    message = "must be a valid email";
                }
                if (message != null) errors.put(c.getName(), message);
            }
            return errors;
        }
    }

    public static void main(String[] args) throws Exception {
        Scanner in = new Scanner(System.in);
        while (in.hasNextLine()) {
            String[] parts = in.nextLine().split(",", -1);
            if (parts.length != 3) continue;
            System.out.println(Validator.validate(new NewUser(parts[0], parts[1], Integer.parseInt(parts[2].trim()))));
        }
    }
}
```

## Explanation
`getRecordComponents()` lists the components with their annotations; the accessor method reads each value. An `if/else if` chain applies the rules in priority order, so only the first failure per field is reported, and the `TreeMap` keeps the output sorted by field name.

## Hints
1. Loop over `object.getClass().getRecordComponents()` and read values with `c.getAccessor().invoke(object)`.
2. Use `isAnnotationPresent` / `getAnnotation` to read constraints and their parameters.
3. An `else if` chain reports only the first failing rule per component.

## Tests
```test name="Valid and invalid users"
@@stdin
ada,ada@example.com,36
 ,not-an-email,12
averyverylongname,x@y,30
bob,bob@@mail.com,13
@@expect
{}
{age=must be at least 13, email=must be a valid email, name=must not be blank}
{email=must be a valid email, name=size must be at most 10}
{email=must be a valid email}
```
