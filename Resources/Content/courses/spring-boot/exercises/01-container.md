---
id: sb-ex-container
title: A mini IoC container
kind: write
difficulty: intermediate
runtime: java
lesson: sb-di
skills: sb-di
---
## Description
Complete `Container.getBean(Class<T> type)`:

- beans are **singletons**: the same instance is returned on every call;
- create a bean by calling its first declared constructor, resolving each parameter with `getBean` (recursively);
- if a parameter type is an **interface**, use the implementation registered with `bind(interfaceType, implementationType)`; an interface without a binding throws `IllegalStateException("No implementation for <SimpleName>")`.

`main` (already written) reads a scenario name from standard input.

## Objective
Implement constructor injection with reflection.

## Starter
```java file=Main.java
import java.util.*;

public class Main {
    static class Container {
        private final Map<Class<?>, Object> singletons = new HashMap<>();
        private final Map<Class<?>, Class<?>> bindings = new HashMap<>();

        void bind(Class<?> type, Class<?> implementation) { bindings.put(type, implementation); }

        <T> T getBean(Class<T> type) throws Exception {
            return type.cast(type.getDeclaredConstructors()[0].newInstance());
        }
    }

    interface Notifier { String send(String message); }
    static class EmailNotifier implements Notifier { public String send(String m) { return "email: " + m; } }
    static class SmsNotifier implements Notifier { public String send(String m) { return "sms: " + m; } }
    static class UserRepository { final List<String> users = new ArrayList<>(List.of("ada", "linus")); }
    static class UserService {
        final UserRepository repository; final Notifier notifier;
        UserService(UserRepository repository, Notifier notifier) { this.repository = repository; this.notifier = notifier; }
        String welcomeAll() { return String.join(", ", repository.users.stream().map(notifier::send).toList()); }
    }

    public static void main(String[] args) throws Exception {
        String scenario = new Scanner(System.in).next();
        Container container = new Container();
        switch (scenario) {
            case "email" -> { container.bind(Notifier.class, EmailNotifier.class); System.out.println(container.getBean(UserService.class).welcomeAll()); }
            case "sms" -> { container.bind(Notifier.class, SmsNotifier.class); System.out.println(container.getBean(UserService.class).welcomeAll()); }
            case "singleton" -> {
                container.bind(Notifier.class, EmailNotifier.class);
                UserService a = container.getBean(UserService.class), b = container.getBean(UserService.class);
                System.out.println((a == b) + " " + (a.repository == container.getBean(UserRepository.class)));
            }
            case "missing" -> {
                try { container.getBean(UserService.class); } catch (IllegalStateException e) { System.out.println(e.getMessage()); }
            }
            default -> System.out.println("unknown scenario");
        }
    }
}
```

## Solution
```java file=Main.java
import java.lang.reflect.Constructor;
import java.util.*;

public class Main {
    static class Container {
        private final Map<Class<?>, Object> singletons = new HashMap<>();
        private final Map<Class<?>, Class<?>> bindings = new HashMap<>();

        void bind(Class<?> type, Class<?> implementation) { bindings.put(type, implementation); }

        <T> T getBean(Class<T> type) throws Exception {
            if (singletons.containsKey(type)) return type.cast(singletons.get(type));
            Class<?> concrete = type;
            if (type.isInterface()) {
                concrete = bindings.get(type);
                if (concrete == null) throw new IllegalStateException("No implementation for " + type.getSimpleName());
            }
            Constructor<?> constructor = concrete.getDeclaredConstructors()[0];
            Class<?>[] parameters = constructor.getParameterTypes();
            Object[] dependencies = new Object[parameters.length];
            for (int i = 0; i < parameters.length; i++) dependencies[i] = getBean(parameters[i]);
            T bean = type.cast(constructor.newInstance(dependencies));
            singletons.put(type, bean);
            return bean;
        }
    }

    interface Notifier { String send(String message); }
    static class EmailNotifier implements Notifier { public String send(String m) { return "email: " + m; } }
    static class SmsNotifier implements Notifier { public String send(String m) { return "sms: " + m; } }
    static class UserRepository { final List<String> users = new ArrayList<>(List.of("ada", "linus")); }
    static class UserService {
        final UserRepository repository; final Notifier notifier;
        UserService(UserRepository repository, Notifier notifier) { this.repository = repository; this.notifier = notifier; }
        String welcomeAll() { return String.join(", ", repository.users.stream().map(notifier::send).toList()); }
    }

    public static void main(String[] args) throws Exception {
        String scenario = new Scanner(System.in).next();
        Container container = new Container();
        switch (scenario) {
            case "email" -> { container.bind(Notifier.class, EmailNotifier.class); System.out.println(container.getBean(UserService.class).welcomeAll()); }
            case "sms" -> { container.bind(Notifier.class, SmsNotifier.class); System.out.println(container.getBean(UserService.class).welcomeAll()); }
            case "singleton" -> {
                container.bind(Notifier.class, EmailNotifier.class);
                UserService a = container.getBean(UserService.class), b = container.getBean(UserService.class);
                System.out.println((a == b) + " " + (a.repository == container.getBean(UserRepository.class)));
            }
            case "missing" -> {
                try { container.getBean(UserService.class); } catch (IllegalStateException e) { System.out.println(e.getMessage()); }
            }
            default -> System.out.println("unknown scenario");
        }
    }
}
```

## Explanation
The container first returns cached singletons, then resolves interfaces through bindings, and finally builds the object after recursively obtaining every constructor parameter. That is the essence of what Spring does at startup (plus scanning, scopes, proxies and lifecycle callbacks).

## Hints
1. Return the cached instance if `singletons` contains the type.
2. For interfaces, look up `bindings` and throw `IllegalStateException` when missing.
3. Resolve each `constructor.getParameterTypes()` entry with `getBean` before `newInstance`.

## Tests
```test name="Interface bindings"
@@stdin
email
@@expect
email: ada, email: linus
```
```test name="Swap the implementation"
@@stdin
sms
@@expect
sms: ada, sms: linus
```
```test name="Singletons"
@@stdin
singleton
@@expect
true true
```
```test name="Missing binding" hidden
@@stdin
missing
@@expect
No implementation for Notifier
```
