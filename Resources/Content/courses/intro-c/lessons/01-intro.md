## Compiled, not interpreted

C is **compiled**: a compiler (here Apple's `clang`) translates the whole source file into machine code *before* anything runs. Press **Try it** — the console shows a separate compile time and then the run.

```c
#include <stdio.h>

int main(void) {
    printf("Hello from C!\n");
    return 0;
}
```

- `#include <stdio.h>` brings in declarations for standard input/output functions such as `printf`.
- Every program starts at `main`. Returning `0` tells the operating system "success".
- Statements end with `;` and blocks use `{ }`. `\n` is a newline — `printf` doesn't add one for you.

## Static types

Every variable has a type fixed at compile time:

```c
#include <stdio.h>

int main(void) {
    int lessons = 16;
    double hours = 4.5;
    char grade = 'A';
    const char *name = "Ada";

    printf("%s finished %d lessons in %.1f hours (grade %c)\n", name, lessons, hours, grade);
    printf("int division: %d, double division: %.2f\n", 7 / 2, 7 / 2.0);
    return 0;
}
```

`printf` uses **format specifiers**: `%d` int, `%f` double (`%.1f` = one decimal), `%c` char, `%s` string. Mismatching them is a classic bug — the compiler warns you (`-Wall` is enabled here). Integer division truncates: `7 / 2` is `3`.

```quiz id=c-intro-q1 type=predict skill=c-basics lang=c
? What does this print?
~~~
#include <stdio.h>
int main(void) {
    int a = 17, b = 5;
    printf("%d %d %.1f\n", a / b, a % b, (double)a / b);
    return 0;
}
~~~
= 3 2 3.4
> Integer division and remainder, then a cast to double for real division.
```

## Input and control flow

`scanf` reads formatted input into variables; `&n` passes the variable's **address** so `scanf` can write into it (pointers come later). `if`, `while` and `for` look just like JavaScript:

```c stdin="5"
#include <stdio.h>

int main(void) {
    int n;
    if (scanf("%d", &n) != 1) {
        printf("not a number\n");
        return 1;
    }
    long factorial = 1;
    for (int i = 2; i <= n; i++) {
        factorial *= i;
    }
    printf("%d! = %ld\n", n, factorial);
    return 0;
}
```

`scanf` returns how many values it read — always check it.

## When things go wrong

Compile errors stop the program before it runs and point to a line. Runtime crashes in C are often blunt: a **segmentation fault** means the program touched memory it doesn't own.

```c error
#include <stdio.h>

int main(void) {
    int numbers[3] = {1, 2, 3};
    int *p = NULL;
    printf("%d\n", numbers[0]);
    printf("%d\n", *p);
    return 0;
}
```

Dev Playground reports the crash signal (`SIGSEGV`) instead of a friendly message: C does not check memory accesses for you. That power and danger is exactly what the later modules on pointers and memory are about.

```quiz id=c-intro-q2 type=single skill=c-basics
? Why does `scanf("%d", &n)` use `&`?
+ It passes the address of `n` so scanf can store the value there
- It converts n to a string
- It is a logical AND
> Functions receive copies of values; to modify a variable, you pass its address.
```

```quiz id=c-intro-q3 type=truefalse skill=c-basics
? C checks array bounds at runtime and raises an error for `numbers[10]` on a 3-element array.
= false
> Out-of-bounds access is undefined behaviour: it may crash, print garbage, or seem to work.
```

```exercise
c-ex-sum-average
```

> [!SUMMARY]
> - C is compiled; programs start in `main` and return 0 on success.
> - Variables have fixed types; `printf` needs matching format specifiers.
> - `scanf("%d", &x)` reads input — check its return value.
> - Memory errors crash with signals such as SIGSEGV; C trusts the programmer.
