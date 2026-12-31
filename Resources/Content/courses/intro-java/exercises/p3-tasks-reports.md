---
id: java-proj-tasks-3
title: "Task manager 3/3: sorting and statistics"
kind: project
difficulty: intermediate
runtime: java
project: java-proj-task-cli
skills: java-project, java-streams
---
## Description
Finish the app with streams:

- `list` now sorts by priority (high → medium → low), then by id; `list open` shows only tasks not done;
- `stats` prints `<n> tasks, <d> done (<p>%) | open: high <h>, medium <m>, low <l>` where `p` is rounded to the nearest integer (0 when there are no tasks) and the open counts include zeros.

## Objective
Sort, filter and aggregate collections with streams and collectors.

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

## Solution
```java file=Main.java
import java.util.*;
import java.util.stream.*;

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

        List<Task> sorted(boolean onlyOpen) {
            return tasks.stream()
                .filter(t -> !onlyOpen || !t.done())
                .sorted(Comparator.comparing(Task::priority).thenComparingInt(Task::id))
                .toList();
        }

        String stats() {
            long done = tasks.stream().filter(Task::done).count();
            long percent = tasks.isEmpty() ? 0 : Math.round(done * 100.0 / tasks.size());
            Map<Priority, Long> open = tasks.stream().filter(t -> !t.done())
                .collect(Collectors.groupingBy(Task::priority, () -> new EnumMap<>(Priority.class), Collectors.counting()));
            String perPriority = Arrays.stream(Priority.values())
                .map(p -> p.name().toLowerCase() + " " + open.getOrDefault(p, 0L))
                .collect(Collectors.joining(", "));
            return tasks.size() + " tasks, " + done + " done (" + percent + "%) | open: " + perPriority;
        }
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
            case "list" -> list.sorted(parts.length > 1 && parts[1].equals("open")).forEach(t -> System.out.println(t.line()));
            case "stats" -> System.out.println(list.stats());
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
Enums compare in declaration order, so `Comparator.comparing(Task::priority)` already sorts high → medium → low. `groupingBy` with an `EnumMap` counts open tasks per priority, and iterating `Priority.values()` prints every priority, even those with zero tasks.

## Hints
1. `Comparator.comparing(Task::priority).thenComparingInt(Task::id)`.
2. Filter with `!onlyOpen || !t.done()` for `list open`.
3. `Collectors.groupingBy(Task::priority, () -> new EnumMap<>(Priority.class), Collectors.counting())`.

## Tests
```test name="Sorted listing"
@@stdin
add low Water plants
add high Pay rent
add medium Email Grace
add high Fix the bike
done 2
list
list open
@@expect
added 1
added 2
added 3
added 4
done 2
2. [x] Pay rent (high)
4. [ ] Fix the bike (high)
3. [ ] Email Grace (medium)
1. [ ] Water plants (low)
4. [ ] Fix the bike (high)
3. [ ] Email Grace (medium)
1. [ ] Water plants (low)
```
```test name="Statistics"
@@stdin
stats
add high A
add low B
add low C
done 3
stats
@@expect
0 tasks, 0 done (0%) | open: high 0, medium 0, low 0
added 1
added 2
added 3
done 3
3 tasks, 1 done (33%) | open: high 1, medium 0, low 1
```
