---
id: c-ex-sum-average
title: Sum and average
kind: write
difficulty: beginner
runtime: c
lesson: c-intro
skills: c-basics
---
## Description
Read an integer `n`, then `n` integers. Print their sum and their average with two decimals:

```text
sum 12
average 4.00
```

For `n = 0`, print `sum 0` and `average 0.00`.

## Objective
Use scanf, a for loop, and correct integer/double arithmetic.

## Starter
```c
#include <stdio.h>

int main(void) {
    int n;
    scanf("%d", &n);
    /* read n numbers, print sum and average */
    return 0;
}
```

## Solution
```c
#include <stdio.h>

int main(void) {
    int n;
    if (scanf("%d", &n) != 1) return 1;
    long sum = 0;
    for (int i = 0; i < n; i++) {
        int x;
        scanf("%d", &x);
        sum += x;
    }
    double average = n > 0 ? (double)sum / n : 0.0;
    printf("sum %ld\n", sum);
    printf("average %.2f\n", average);
    return 0;
}
```

## Explanation
The cast `(double)sum` makes the division happen in floating point; without it, `sum / n` would truncate. Checking `n > 0` avoids dividing by zero.

## Hints
1. Use a `for` loop that runs `n` times, calling `scanf("%d", &x)` each time.
2. Accumulate into a `long sum`.
3. Convert before dividing: `(double)sum / n`, and print with `%.2f`.

## Tests
```test name="Three numbers"
@@stdin
3
2 4 6
@@expect
sum 12
average 4.00
```
```test name="Non-integer average"
@@stdin
2
1 2
@@expect
sum 3
average 1.50
```
```test name="Empty" hidden
@@stdin
0
@@expect
sum 0
average 0.00
```
