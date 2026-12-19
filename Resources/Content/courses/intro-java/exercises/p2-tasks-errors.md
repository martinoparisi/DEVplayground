---
id: java-proj-tasks-2
title: "Task manager 2/3: done, remove and errors"
kind: project
difficulty: beginner
runtime: java
project: java-proj-task-cli
skills: java-project
---
## Description
Add commands and make the program robust:

- `done <id>` marks a task done → `done <id>`; `remove <id>` deletes it → `remove <id>`;
- a missing task → `error: no task <id>`; an id that isn't a number → `error: invalid id <text>`;
- `add` with an unknown priority → `error: unknown priority <text>`; `add` without a title → `error: usage add <priority> <title>`;
- any other command → `error: unknown command <name>`.

The program must never crash on bad input.

## Objective
Validate input and report errors instead of crashing.

## Starter
```java file=Main.java
import java.util.*;

public class Main {
    enum Priority { HIGH, MEDIUM, LOW }

    record Task(int id, String title, Priority priority, boolean done) {
        Task markDone() { return new Task(id, title, priority, true); }
        String line() { return id + ". [" + (done ? "x" : " ") + "] " + title + " (" + priority.name().toLowerCase() + ")"; }
    }

    static class TaskList {
        private final List<Task> tasks = new ArrayList<>();
        private int nextId = 1;

        Task add(String title, Priority priority) {
            Task task = new Task(nextId++, title, priority, false);
            tasks.add(task);
            return task;
        }

        List<Task> all() { return List.copyOf(tasks); }
    }

    public static void main(String[] args) {
        TaskList list = new TaskList();
        Scanner in = new Scanner(System.in);
        while (in.hasNextLine()) {
            String line = in.nextLine().trim();
            if (line.isEmpty()) continue;
            String[] parts = line.split("\\s+", 3);
            switch (parts[0]) {
                case "add" -> {
                    Task task = list.add(parts[2], Priority.valueOf(parts[1].toUpperCase()));
                    System.out.println("added " + task.id());
                }
                case "list" -> list.all().forEach(t -> System.out.println(t.line()));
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
    enum Priority { HIGH, MEDIUM, LOW }

    record Task(int id, String title, Priority priority, boolean done) {
        Task markDone() { return new Task(id, title, priority, true); }
        String line() { return id + ". [" + (done ? "x" : " ") + "] " + title + " (" + priority.name().toLowerCase() + ")"; }
    }

    static class TaskList {
        private final List<Task> tasks = new ArrayList<>();
        private int nextId = 1;

        Task add(String title, Priority priority) {
            Task task = new Task(nextId++, title, priority, false);
            tasks.add(task);
            return task;
        }

        List<Task> all() { return List.copyOf(tasks); }

        boolean markDone(int id) {
            for (int i = 0; i < tasks.size(); i++) {
                if (tasks.get(i).id() == id) {
                    tasks.set(i, tasks.get(i).markDone());
                    return true;
                }
            }
            return false;
        }

        boolean remove(int id) { return tasks.removeIf(t -> t.id() == id); }
    }

    static void run(TaskList list, String line) {
        String[] parts = line.split("\\s+", 3);
        switch (parts[0]) {
            case "add" -> {
                if (parts.length < 3) { System.out.println("error: usage add <priority> <title>"); return; }
                Priority priority;
                try {
                    priority = Priority.valueOf(parts[1].toUpperCase());
                } catch (IllegalArgumentException e) {
                    System.out.println("error: unknown priority " + parts[1]);
                    return;
                }
                System.out.println("added " + list.add(parts[2], priority).id());
            }
            case "list" -> list.all().forEach(t -> System.out.println(t.line()));
            case "done", "remove" -> {
                if (parts.length < 2) { System.out.println("error: usage " + parts[0] + " <id>"); return; }
                int id;
                try {
                    id = Integer.parseInt(parts[1]);
                } catch (NumberFormatException e) {
                    System.out.println("error: invalid id " + parts[1]);
                    return;
                }
                boolean ok = parts[0].equals("done") ? list.markDone(id) : list.remove(id);
                System.out.println(ok ? parts[0] + " " + id : "error: no task " + id);
            }
            default -> System.out.println("error: unknown command " + parts[0]);
        }
    }

    public static void main(String[] args) {
        TaskList list = new TaskList();
        Scanner in = new Scanner(System.in);
        while (in.hasNextLine()) {
            String line = in.nextLine().trim();
            if (!line.isEmpty()) run(list, line);
        }
    }
}
```

## Explanation
Each failure mode is caught where it happens: `NumberFormatException` for ids, `IllegalArgumentException` from `valueOf` for priorities, and length checks for missing arguments. Records are immutable, so marking a task done replaces it with a new record.

## Hints
1. Move command handling into a `run(list, line)` method with early returns for errors.
2. Catch `NumberFormatException` around `Integer.parseInt`.
3. `tasks.removeIf(t -> t.id() == id)` returns whether something was removed.

## Tests
```test name="Done and remove"
@@stdin
add high Buy milk
add low Read a book
done 1
remove 2
list
@@expect
added 1
added 2
done 1
remove 2
1. [x] Buy milk (high)
```
```test name="Errors never crash"
@@stdin
add urgent Fix bug
add low
done 7
remove abc
dance
add medium Still works
list
@@expect
error: unknown priority urgent
error: usage add <priority> <title>
error: no task 7
error: invalid id abc
error: unknown command dance
added 1
1. [ ] Still works (medium)
```
