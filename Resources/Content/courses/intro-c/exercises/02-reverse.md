---
id: c-ex-reverse
title: Reverse in place
kind: write
difficulty: beginner
runtime: c
lesson: c-pointers
skills: c-pointers
---
## Description
Write `void reverse(int *values, size_t count)` that reverses the array **in place** using two pointers that move towards each other. The tests add a `main` that calls it.

## Objective
Use pointer arithmetic and swap through pointers.

## Starter
```c
#include <stdio.h>

void reverse(int *values, size_t count) {
    (void)values;
    (void)count;
}
```

## Solution
```c
#include <stdio.h>

void reverse(int *values, size_t count) {
    if (count < 2) return;
    int *left = values;
    int *right = values + count - 1;
    while (left < right) {
        int tmp = *left;
        *left++ = *right;
        *right-- = tmp;
    }
}
```

## Explanation
`left` starts at the first element and `right` at the last; each step swaps them and moves both inwards until they meet. The early return handles empty and one-element arrays (and avoids computing `values - 1`).

## Hints
1. `int *right = values + count - 1;` points at the last element.
2. Swap `*left` and `*right` with a temporary variable.
3. Loop while `left < right`.

## Tests
```test name="Odd length"
@@append
int main(void) {
    int a[] = {1, 2, 3, 4, 5};
    reverse(a, 5);
    for (int i = 0; i < 5; i++) printf("%d ", a[i]);
    printf("\n");
    return 0;
}
@@expect
5 4 3 2 1
```
```test name="Even and tiny arrays" hidden
@@append
int main(void) {
    int a[] = {7, 8};
    int b[] = {9};
    reverse(a, 2);
    reverse(b, 1);
    reverse(NULL, 0);
    printf("%d %d %d\n", a[0], a[1], b[0]);
    return 0;
}
@@expect
8 7 9
```
