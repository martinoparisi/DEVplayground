## Three kinds of errors

| Kind | When | Symptom | Example |
|------|------|---------|---------|
| Syntax error | Before running | Program won't start | Missing `:` or `)` |
| Runtime error | While running | Program stops with an exception | Dividing by zero |
| Logic error | While running | Wrong result, **no message** | Using `>` instead of `>=` |

Syntax and runtime errors are loud: the message tells you the type and the line. Logic errors are silent — the most dangerous kind, found only by testing and tracing.

## Read the message, all of it

Error messages are precise. This one tells you the line, the operation, and the types involved:

```python error
prices = [2.5, 3.0]
total = sum(prices)
print("Total: " + total)
```

`TypeError: can only concatenate str (not "float") to str` — a string and a float were joined with `+`. The fix (an f-string, or `str(total)`) follows directly from the message.

## Print-tracing

When the result is wrong but there is no error, make the program show its state:

```python
def apply_discount(price, percent):
    discount = price * percent / 100
    print(f"debug: price={price} percent={percent} discount={discount}")
    return price - discount

print(apply_discount(80, 25))
print(apply_discount(80, 0.25))
```

The debug line immediately shows the second call passed `0.25` meaning "25%" — a mismatch between how the function and its caller understand the input. Remove debug prints once the bug is fixed.

## Divide and conquer

When you don't know *where* a bug is, halve the search space: check the state in the middle of the program. If it's already wrong, the bug is in the first half; otherwise the second. Repeat. Ten checks narrow down a thousand lines.

> [!TIP] Rubber duck debugging
> Explain the code line by line, out loud, to someone — or a rubber duck. Saying what each line *should* do often reveals the line that doesn't.

## Reproduce first

A bug you cannot reproduce cannot be verified as fixed. Find the smallest input that triggers it, and keep it: it becomes a test case. In Dev Playground every exercise test is exactly that — a reproducible input with an expected output.

```quiz id=fun-dbg-q1 type=single skill=fun-debugging
? A program prints the wrong total but no error. What kind of error is it?
- Syntax error
- Runtime error
+ Logic error
> The program runs to completion — it just computes the wrong thing.
```

```quiz id=fun-dbg-q2 type=single skill=fun-debugging
? You have a 400-line script whose final result is wrong. What is the most efficient first step?
- Rewrite the whole script
- Add prints after every line
+ Check the state around the middle to learn which half contains the bug
- Change operators until the result looks right
> Bisection finds the faulty region in a handful of checks; random changes create new bugs.
```

```quiz id=fun-dbg-q3 type=predict skill=fun-debugging
? This should count the numbers above 10, but has a logic error. What does it actually print?
~~~
values = [5, 12, 10, 30]
count = 0
for v in values:
    if v >= 10:
        count = count + 1
print(count)
~~~
= 3
> `>=` also counts the 10, giving 3 instead of the intended 2 — a classic boundary bug.
```

```exercise
fun-ex-debug-total
```

> [!SUMMARY]
> - Syntax errors stop the start, runtime errors stop execution, logic errors produce wrong results silently.
> - Read the whole error message; it usually contains the fix.
> - Print-trace state, bisect the program, reproduce before fixing.
