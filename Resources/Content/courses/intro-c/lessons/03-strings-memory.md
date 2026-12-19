## Strings are char arrays

C has no string type. A string is an array of `char` that ends with the **null character** `'\0'`. Functions in `<string.h>` walk the bytes until they find it.

```c
#include <stdio.h>
#include <string.h>
#include <ctype.h>

int main(void) {
    char word[] = "Hello";            // 6 bytes: H e l l o \0
    printf("%zu chars, %zu bytes\n", strlen(word), sizeof word);

    char upper[16];
    size_t i = 0;
    for (; word[i] != '\0'; i++) upper[i] = (char)toupper((unsigned char)word[i]);
    upper[i] = '\0';                  // don't forget the terminator!
    printf("%s -> %s\n", word, upper);

    char greeting[32];
    snprintf(greeting, sizeof greeting, "%s, %s!", word, "world");   // bounded, always terminated
    printf("%s (%d)\n", greeting, strcmp(word, "Hello") == 0);
    return 0;
}
```

- `strlen` counts characters before `'\0'`; `sizeof` of an array counts bytes including it.
- Compare strings with `strcmp` (0 means equal), never with `==` (that compares addresses).
- Prefer `snprintf` to `strcpy`/`sprintf`: it never writes past the buffer.

## The heap: malloc and free

Local variables live on the **stack** and disappear when the function returns. Memory you request with `malloc` lives on the **heap** until you `free` it. This is how C builds data whose size is known only at runtime.

```c
#include <stdio.h>
#include <stdlib.h>

int *range(int n) {
    int *values = malloc((size_t)n * sizeof *values);
    if (values == NULL) return NULL;          // allocation can fail
    for (int i = 0; i < n; i++) values[i] = i * i;
    return values;                            // the caller now owns this memory
}

int main(void) {
    int n = 6;
    int *squares = range(n);
    if (!squares) return 1;
    for (int i = 0; i < n; i++) printf("%d ", squares[i]);
    printf("\n");
    free(squares);                            // give it back exactly once
    squares = NULL;
    return 0;
}
```

To grow a buffer, `realloc(ptr, newSize)` returns a (possibly moved) larger block. Always assign the result to a temporary first, so you don't lose the original pointer if it fails.

> [!MISTAKE] The three classic heap bugs
> **Leak**: forgetting `free`. **Use after free**: reading memory after freeing it. **Double free**: calling `free` twice. All three are undefined behaviour; tools like AddressSanitizer (`-fsanitize=address`) catch them.

```quiz id=c-mem-q1 type=predict skill=c-memory lang=c
? What does this print?
~~~
#include <stdio.h>
#include <string.h>
int main(void) {
    char s[10] = "abc";
    strcat(s, "de");
    printf("%zu %zu %c\n", strlen(s), sizeof s, s[4]);
    return 0;
}
~~~
= 5 10 e
> The array has 10 bytes; the string inside it has 5 characters, the last being 'e'.
```

```quiz id=c-mem-q2 type=multiple skill=c-memory
? Which are bugs?
+ Returning the address of a local array from a function
+ Using a pointer after passing it to `free`
- Calling `free(NULL)`
+ Copying a 20-character string into `char buf[10]` with `strcpy`
> `free(NULL)` is defined to do nothing; the others corrupt or read invalid memory.
```

```exercise
c-ex-word-tools
```

> [!SUMMARY]
> - Strings are `'\0'`-terminated char arrays; compare with `strcmp`, build with `snprintf`.
> - `malloc` memory lives until `free`; check for NULL and free exactly once.
> - Buffer overflows, leaks and use-after-free are the bugs C won't catch for you.
