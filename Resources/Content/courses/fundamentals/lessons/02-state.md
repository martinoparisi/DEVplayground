## What "state" means

At any moment while a program runs, its variables hold particular values. That snapshot is the program's **state**. Each statement either reads state, changes it, or both. Understanding a program means understanding how its state evolves.

```python
balance = 100
balance = balance - 30
fee = 2
balance = balance - fee
print(balance)
```

After line 1 the state is `balance = 100`. After line 2 it is `70`. Line 3 adds `fee = 2`. Line 4 makes `balance` 68.

## Trace tables

A **trace table** records the state after every step. It is the single most effective tool for understanding unfamiliar code — and for finding bugs. Columns are variables; each row is a step.

```python
a = 3
b = 5
a = a + b
b = a - b
a = a - b
print(a, b)
```

| Step | a | b |
|------|---|---|
| `a = 3` | 3 | — |
| `b = 5` | 3 | 5 |
| `a = a + b` | 8 | 5 |
| `b = a - b` | 8 | 3 |
| `a = a - b` | 5 | 3 |

The program swaps `a` and `b` using arithmetic. Tracing reveals the trick that reading alone hides.

```quiz id=fun-state-q1 type=predict skill=fun-state
? Trace it, then type the output.
~~~
x = 2
y = x * 3
x = y - x
y = y + x
print(x, y)
~~~
= 4 10
> x=2, y=6, then x = 6 − 2 = 4, then y = 6 + 4 = 10.
```

## State inside loops

Loops are where tracing pays off most, because the same lines change state again and again:

```python
total = 0
count = 0
for value in [4, 8, 15]:
    total = total + value
    count = count + 1
print(total / count)
```

| Iteration | value | total | count |
|-----------|-------|-------|-------|
| start | — | 0 | 0 |
| 1 | 4 | 4 | 1 |
| 2 | 8 | 12 | 2 |
| 3 | 15 | 27 | 3 |

The final average is 27 / 3 = 9.0.

> [!MISTAKE] Guessing instead of tracing
> When output surprises you, don't change code at random. Write down the state step by step until reality and your expectation diverge — that line is where the bug or the misunderstanding lives.

```quiz id=fun-state-q2 type=predict skill=fun-state
? What does this print?
~~~
n = 1
for i in range(4):
    n = n * 2
print(n)
~~~
= 16
> The loop runs four times: 1 → 2 → 4 → 8 → 16.
```

```quiz id=fun-state-q3 type=single skill=fun-state
? Why is a trace table useful when debugging?
- It makes the program run faster
+ It shows exactly where the actual state stops matching what you expected
- It fixes syntax errors automatically
> Comparing expected and actual state step by step pinpoints the first wrong step.
```

> [!PRACTICE] Professional tracing
> Debuggers in IDEs show variables' values as you step through code — an automated trace table. The print-based version you use here works everywhere, including on servers and in tests.

> [!SUMMARY]
> - State is the current values of a program's variables.
> - Every statement reads and/or changes state.
> - Trace tables record state step by step and expose surprises.
