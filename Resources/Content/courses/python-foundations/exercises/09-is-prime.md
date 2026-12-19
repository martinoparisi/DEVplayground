---
id: py-ex-is-prime
title: Is it prime?
kind: write
difficulty: intermediate
runtime: python
lesson: py-functions
skills: py-functions, py-loops
---
## Description
Write a function `is_prime(n)` that **returns** `True` if `n` is a prime number and `False` otherwise.

A prime is an integer greater than 1 whose only divisors are 1 and itself. Numbers below 2 (including 0 and negatives) are not prime.

The tests call your function directly — don't read input or print inside it.

## Objective
Write a function that returns a boolean and exits early.

## Starter
```python
def is_prime(n):
    # Return True if n is prime, otherwise False.
    pass
```

## Solution
```python
def is_prime(n):
    if n < 2:
        return False
    divisor = 2
    while divisor * divisor <= n:
        if n % divisor == 0:
            return False
        divisor += 1
    return True
```

## Explanation
Any divisor larger than √n would pair with one smaller than √n, so checking up to `divisor * divisor <= n` is enough. Returning `False` as soon as a divisor is found stops the loop early.

## Hints
1. Handle the special cases first: anything below 2 is not prime.
2. Try every possible divisor from 2 upward; if `n % d == 0`, `n` is not prime.
3. You only need to test divisors while `d * d <= n`. If none divides `n`, return `True` after the loop.

## Tests
```test name="Two is prime"
@@append
print(is_prime(2))
@@expect
True
```
```test name="Primes below 20"
@@append
print([n for n in range(20) if is_prime(n)])
@@expect
[2, 3, 5, 7, 11, 13, 17, 19]
```
```test name="Below two"
@@append
print(is_prime(1), is_prime(0), is_prime(-7))
@@expect
False False False
```
```test name="Larger numbers" hidden
@@append
print(is_prime(97), is_prime(91), is_prime(7919))
@@expect
True False True
```

## Checks
- require `return` The function must return its result, not print it.
