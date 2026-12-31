## Addresses and pointers

Every variable lives at an **address** in memory. A **pointer** is a variable that stores an address. `&x` gives the address of `x`; `*p` follows a pointer to the value it points to (**dereferencing**).

```c
#include <stdio.h>

int main(void) {
    int score = 42;
    int *p = &score;          // p holds the address of score

    printf("score = %d\n", score);
    printf("*p    = %d\n", *p);
    *p = 99;                  // writes through the pointer
    printf("score is now %d\n", score);
    printf("p points %s score\n", p == &score ? "to" : "away from");
    return 0;
}
```

Pointers are how C functions modify their caller's variables. C passes arguments **by value**, so a function receives copies — unless you pass addresses:

```c
#include <stdio.h>

void swap(int *a, int *b) {
    int tmp = *a;
    *a = *b;
    *b = tmp;
}

int main(void) {
    int x = 1, y = 2;
    swap(&x, &y);
    printf("x=%d y=%d\n", x, y);
    return 0;
}
```

## Arrays decay to pointers

An array name used in an expression becomes a pointer to its first element. `a[i]` is defined as `*(a + i)`: pointer arithmetic moves in units of the element size, not bytes.

```c
#include <stdio.h>

long sum(const int *values, size_t count) {   // a function never receives the array itself
    long total = 0;
    for (const int *p = values; p < values + count; p++) {
        total += *p;
    }
    return total;
}

int main(void) {
    int data[] = {3, 1, 4, 1, 5, 9};
    size_t n = sizeof data / sizeof data[0];     // works only where the array is declared
    printf("%zu elements, sum %ld\n", n, sum(data, n));
    printf("data[2] = %d = %d\n", data[2], *(data + 2));
    return 0;
}
```

> [!WARNING] Arrays don't know their length
> Inside `sum`, `values` is just a pointer: `sizeof values` is 8, not the array size. Always pass the length alongside the pointer.

## NULL and dangling pointers

`NULL` means "points nowhere". Dereferencing it crashes (SIGSEGV). Worse, a pointer to a variable that no longer exists — such as a local of a function that has returned — is **dangling**: it may appear to work and then corrupt memory later. Never return the address of a local variable.

```quiz id=c-ptr-q1 type=predict skill=c-pointers lang=c
? What does this print?
~~~
#include <stdio.h>
int main(void) {
    int a[] = {10, 20, 30, 40};
    int *p = a + 1;
    p[1] += 5;
    printf("%d %d %ld\n", *p, a[2], (long)(p - a));
    return 0;
}
~~~
= 20 35 1
> `p` points at `a[1]`, so `p[1]` is `a[2]`; subtracting pointers gives a distance in elements.
```

```quiz id=c-ptr-q2 type=single skill=c-pointers
? A function needs to change the caller's `int count`. Which parameter type do you use?
+ `int *count`
- `int count`
- `const int *count`
- `int count[]` with `sizeof`
> Pass the address and write through the pointer.
```

```exercise
c-ex-reverse
```

> [!SUMMARY]
> - `&x` is an address, `*p` dereferences; pointers let functions modify caller data.
> - `a[i]` equals `*(a + i)`; arrays passed to functions become pointers — pass the length too.
> - Never dereference NULL or keep pointers to variables that no longer exist.
