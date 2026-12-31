---
id: java-proj-tasks-1
title: "Task manager 1/3: model and commands"
kind: project
difficulty: beginner
runtime: java
project: java-proj-task-cli
skills: java-project, java-collections
---
## Description
The program reads one command per line from standard input. Implement:

- an enum `Priority` (`HIGH`, `MEDIUM`, `LOW`) and a record `Task(int id, String title, Priority priority, boolean done)`;
- a `TaskList` class that assigns ids from 1 and returns its tasks as an unmodifiable list;
- `add <priority> <title words…>` → prints `added <id>`;
- `list` → prints each task as `1. [ ] Buy milk (high)` (`[x]` when done), in insertion order.

Blank lines are ignored.

## Objective
Model data with a record and an enum, and parse simple commands.

## Starter
```java file=Main.java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        while (in.hasNextLine()) {
            System.out.println("?");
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

## Explanation
The record holds immutable task data; `TaskList` owns the mutable list and hands out a copy (`List.copyOf`) so callers can't modify it behind its back. `split("\\s+", 3)` keeps the title's spaces in the third part.

## Hints
1. `record Task(int id, String title, Priority priority, boolean done)` with a method that formats the line.
2. Split with `line.split("\\s+", 3)`: command, priority, title.
3. `Priority.valueOf(parts[1].toUpperCase())` converts the text.

## Tests
```test name="Add and list"
@@stdin
add high Buy milk
add low Read a book

add medium Call Ada back
list
@@expect
added 1
added 2
added 3
1. [ ] Buy milk (high)
2. [ ] Read a book (low)
3. [ ] Call Ada back (medium)
```
