## Why loops

Printing the numbers 1 to 1000 with a thousand `print` lines would be absurd. A **loop** repeats a block of code. Python has two kinds: `for` repeats once for each item in a sequence, and `while` repeats as long as a condition stays true.

## for and range

`range(n)` produces the integers `0, 1, …, n-1`. A `for` loop binds a variable to each value in turn and runs the block:

```python
for i in range(5):
    print("Round", i)
```

`range` takes up to three arguments: `range(start, stop, step)`. The **stop value is never included**:

```python
for n in range(2, 11, 2):
    print(n, end=" ")
print()
for n in range(5, 0, -1):
    print(n, end=" ")
print("Liftoff!")
```

`for` works with any sequence, not only numbers — strings yield their characters, and lists (next module) yield their items:

```python
for letter in "Python":
    print(letter.upper(), end=" ")
print()
```

```quiz id=py-loop-q1 type=predict skill=py-loops
? What does this print?
~~~
for i in range(1, 10, 3):
    print(i, end=",")
print()
~~~
= 1,4,7,
> Start at 1, add 3 each time: 1, 4, 7. The next value, 10, reaches the stop and is excluded.
```

## The accumulator pattern

A very common shape: start with an initial value **before** the loop, update it **inside** the loop, use it **after**.

```python
total = 0
for n in range(1, 101):
    total += n
print("Sum of 1..100 =", total)
```

The same pattern counts things (`count += 1` when a condition holds), finds maxima (`if x > best: best = x`), or builds strings.

> [!MISTAKE] Resetting the accumulator inside the loop
> Putting `total = 0` inside the loop resets it every iteration, so the result only reflects the last item. Initialise accumulators *before* the loop.

## while loops

Use `while` when you don't know in advance how many repetitions you need — for example, repeating until a value reaches a target:

```python
balance = 1000.0
years = 0
while balance < 2000:
    balance *= 1.05
    years += 1
print(f"Doubled after {years} years: {balance:.2f}")
```

The condition is checked **before** each iteration. Something inside the loop must eventually make it false; otherwise the loop never ends.

```python error
count = 0
while count < 3:
    print("This runs forever")
```

Dev Playground stops this example when it hits the output or time limit. The bug: `count` never changes. Adding `count += 1` inside the loop fixes it.

## break and continue

- `break` exits the loop immediately.
- `continue` skips the rest of the current iteration and moves to the next one.

```python
for n in range(1, 20):
    if n % 2 == 0:
        continue          # skip even numbers
    if n > 9:
        break             # stop completely
    print(n, end=" ")
print()
```

A common idiom combines `while True` with `break` to repeat until valid input arrives:

```python stdin="abc\n-4\n12"
while True:
    text = input("Positive number: ")
    if text.isdigit() and int(text) > 0:
        break
    print("Try again")
print("Thanks:", text)
```

```quiz id=py-loop-q2 type=predict skill=py-loops
? What does this print?
~~~
total = 0
n = 1
while n <= 4:
    total += n * n
    n += 1
print(total)
~~~
= 30
> 1 + 4 + 9 + 16 = 30.
```

```quiz id=py-loop-q3 type=single skill=py-loops
? You need to keep asking for a password until it matches. Which loop fits best?
- `for i in range(3):`
+ `while True:` with `break` when it matches
- A `for` loop over the password's characters
> The number of attempts is unknown in advance, so a `while` loop (with `break` on success) is the natural fit. Use `for` with `range` when you *want* a fixed limit of attempts.
```

## Nested loops

A loop inside a loop runs the inner loop completely for every iteration of the outer one — useful for grids and tables:

```python
for row in range(1, 4):
    for col in range(1, 4):
        print(f"{row * col:3}", end="")
    print()
```

```exercise
py-ex-fizzbuzz
```

```exercise
py-ex-digit-sum
```

> [!SUMMARY]
> - `for x in range(start, stop, step)` repeats a known number of times; `stop` is excluded.
> - `while condition:` repeats until the condition becomes false — make sure it eventually does.
> - Accumulator pattern: initialise before, update inside, use after.
> - `break` exits a loop; `continue` skips to the next iteration.
