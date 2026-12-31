---
id: c-ex-word-tools
title: Duplicate and capitalise
kind: write
difficulty: intermediate
runtime: c
lesson: c-memory
skills: c-memory
---
## Description
Write `char *capitalize_words(const char *text)` that returns a **newly allocated** copy of `text` in which the first letter of every word is upper-case and the other letters lower-case (words are separated by spaces). The caller frees the result. Return `NULL` if allocation fails.

`"hello WORLD  of c"` → `"Hello World  Of C"`

## Objective
Allocate exactly enough memory, copy characters, and terminate the string.

## Starter
```c
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *capitalize_words(const char *text) {
    return (char *)text;
}
```

## Solution
```c
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *capitalize_words(const char *text) {
    size_t length = strlen(text);
    char *result = malloc(length + 1);
    if (!result) return NULL;
    int start = 1;
    for (size_t i = 0; i < length; i++) {
        unsigned char c = (unsigned char)text[i];
        if (c == ' ') {
            result[i] = ' ';
            start = 1;
        } else {
            result[i] = (char)(start ? toupper(c) : tolower(c));
            start = 0;
        }
    }
    result[length] = '\0';
    return result;
}
```

## Explanation
`strlen(text) + 1` bytes leave room for the terminator. A flag remembers whether the next character starts a word. Returning a fresh buffer (instead of the input) means the caller can free it — and the input, which may be a string literal, is never modified.

## Hints
1. `malloc(strlen(text) + 1)` and check for NULL.
2. Keep an `int start = 1;` flag that becomes 1 after each space.
3. Write the terminating `'\0'` at the end.

## Tests
```test name="Mixed case"
@@append
int main(void) {
    char *s = capitalize_words("hello WORLD  of c");
    printf("[%s]\n", s);
    free(s);
    return 0;
}
@@expect
[Hello World  Of C]
```
```test name="Edge cases" hidden
@@append
int main(void) {
    char *a = capitalize_words("");
    char *b = capitalize_words(" x");
    printf("[%s][%s]\n", a, b);
    free(a);
    free(b);
    return 0;
}
@@expect
[][ X]
```
