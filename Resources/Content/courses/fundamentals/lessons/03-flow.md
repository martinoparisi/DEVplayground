## Three building blocks

Every program, no matter how large, is built from three ways of ordering steps:

1. **Sequence** — do this, then that.
2. **Selection** — do this *only if* a condition holds (if/else).
3. **Repetition** — do this *again and again* while a condition holds (loops).

It was proved in the 1960s (the *structured program theorem*) that these three are enough to express any computation.

## Selection in pseudocode and code

Pseudocode:

```text
if the password is correct
    show the dashboard
otherwise
    show an error and count the failed attempt
```

Python:

```python
password = "hunter2"
attempt = "hunter2"
failed = 0
if attempt == password:
    print("Dashboard")
else:
    print("Wrong password")
    failed = failed + 1
print("failed attempts:", failed)
```

A condition is an expression that is either true or false. Choose conditions that cover **every** case: what happens when a value is exactly on the boundary (`>=` vs `>`)? Boundaries are where most selection bugs hide.

```quiz id=fun-flow-q1 type=single skill=fun-flow
? Shipping is free for orders of 50 € or more. Which condition is correct?
- `total > 50`
+ `total >= 50`
- `total < 50`
- `total == 50`
> "50 or more" includes exactly 50, so you need `>=`. Checking boundaries is a habit worth building.
```

## Repetition and termination

A loop needs three things to be correct:

- **Initialisation** — the state before the first iteration.
- **Progress** — each iteration moves closer to the end.
- **Termination condition** — the loop eventually stops.

```python
countdown = 3
while countdown > 0:
    print(countdown)
    countdown = countdown - 1
print("Go!")
```

Here `countdown = 3` initialises, `countdown - 1` makes progress, and `countdown > 0` eventually becomes false. Remove the progress line and the loop never ends — an **infinite loop**.

```quiz id=fun-flow-q2 type=predict skill=fun-flow
? What does this print?
~~~
n = 10
steps = 0
while n != 1:
    if n % 2 == 0:
        n = n // 2
    else:
        n = 3 * n + 1
    steps = steps + 1
print(steps)
~~~
= 6
> 10 → 5 → 16 → 8 → 4 → 2 → 1: six steps. (This is the Collatz sequence; nobody has proved it always reaches 1!)
```

## Combining the blocks

Real logic nests the blocks: a loop containing a decision containing another sequence. Indentation (or braces in other languages) shows the nesting.

```python
for hour in range(6, 24, 4):
    if hour < 12:
        greeting = "Good morning"
    elif hour < 18:
        greeting = "Good afternoon"
    else:
        greeting = "Good evening"
    print(hour, greeting)
```

```quiz id=fun-flow-q3 type=multiple skill=fun-flow
? Which are required for a correct `while` loop? Select all that apply.
+ The condition can eventually become false
+ The loop body makes progress toward that
- The loop must contain an `if`
> Without progress toward a false condition the loop never ends. An `if` is optional.
```

```exercise
fun-ex-countdown
```

> [!SUMMARY]
> - Sequence, selection and repetition can express any algorithm.
> - Test conditions at their boundaries.
> - Loops need initialisation, progress and a termination condition.
