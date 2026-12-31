---
id: c-proj-index-1
title: "Word index 1/3: a growable array"
kind: project
difficulty: intermediate
runtime: c
project: c-proj-word-index
skills: c-project, c-memory
---
## Description
Implement `StrVec`, a dynamic array of strings:

- `vec_init(v)` starts empty (`items = NULL`, size and capacity 0);
- `vec_push(v, s)` appends a **copy** of `s`; when full, capacity grows to 4 the first time, then **doubles** (use `realloc`); returns 0, or -1 if memory runs out;
- `vec_get(v, i)` returns item `i`, or `NULL` when out of range;
- `vec_free(v)` frees every string and the array, and resets the vector.

The tests add a `main`.

## Objective
Manage a growable buffer with realloc and own the strings it stores.

## Starter
```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char **items;
    size_t size;
    size_t capacity;
} StrVec;

void vec_init(StrVec *v) { (void)v; }
int vec_push(StrVec *v, const char *s) { (void)v; (void)s; return -1; }
const char *vec_get(const StrVec *v, size_t i) { (void)v; (void)i; return NULL; }
void vec_free(StrVec *v) { (void)v; }
```

## Solution
```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char **items;
    size_t size;
    size_t capacity;
} StrVec;

void vec_init(StrVec *v) {
    v->items = NULL;
    v->size = 0;
    v->capacity = 0;
}

/* Appends a copy of s. Returns 0 on success, -1 if memory runs out. */
int vec_push(StrVec *v, const char *s) {
    if (v->size == v->capacity) {
        size_t capacity = v->capacity ? v->capacity * 2 : 4;
        char **items = realloc(v->items, capacity * sizeof *items);
        if (!items) return -1;
        v->items = items;
        v->capacity = capacity;
    }
    char *copy = malloc(strlen(s) + 1);
    if (!copy) return -1;
    strcpy(copy, s);
    v->items[v->size++] = copy;
    return 0;
}

const char *vec_get(const StrVec *v, size_t i) {
    return i < v->size ? v->items[i] : NULL;
}

void vec_free(StrVec *v) {
    for (size_t i = 0; i < v->size; i++) free(v->items[i]);
    free(v->items);
    vec_init(v);
}
```

## Explanation
Doubling the capacity makes appends amortised O(1): the array is copied rarely. Storing copies means the vector owns its strings, so callers can reuse their buffers and `vec_free` knows exactly what to release.

## Hints
1. When `size == capacity`, compute the new capacity and `realloc(v->items, capacity * sizeof *v->items)`.
2. Copy the string with `malloc(strlen(s) + 1)` + `strcpy`.
3. `vec_free` frees each item, then the array.

## Tests
```test name="Push, get and growth"
@@append
int main(void) {
    StrVec v;
    vec_init(&v);
    char word[16];
    for (int i = 0; i < 9; i++) {
        snprintf(word, sizeof word, "w%d", i);
        vec_push(&v, word);
        if (i == 0 || i == 4 || i == 8) printf("size %zu capacity %zu\n", v.size, v.capacity);
    }
    strcpy(word, "changed");
    printf("%s %s %s\n", vec_get(&v, 0), vec_get(&v, 8), vec_get(&v, 9) ? "?" : "NULL");
    vec_free(&v);
    printf("after free %zu %zu %s\n", v.size, v.capacity, v.items ? "?" : "NULL");
    return 0;
}
@@expect
size 1 capacity 4
size 5 capacity 8
size 9 capacity 16
w0 w8 NULL
after free 0 0 NULL
```
