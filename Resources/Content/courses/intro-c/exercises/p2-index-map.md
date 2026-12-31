---
id: c-proj-index-2
title: "Word index 2/3: a hash map"
kind: project
difficulty: intermediate
runtime: c
project: c-proj-word-index
skills: c-project, c-structs
---
## Description
Add a hash map from strings to counts, with **separate chaining** (each bucket is a linked list of `Entry`):

- `map_init(m, bucket_count)` allocates the buckets (all `NULL`, use `calloc`);
- `map_inc(m, key)` finds the key in its bucket and increments its count, or inserts a copy of the key with count 1 at the head of the list; returns the new count (-1 on allocation failure); `m->size` counts distinct keys;
- `map_get(m, key)` returns the count, or 0;
- `map_free(m)` frees every entry, key and the bucket array.

Use the djb2 hash: start with 5381 and for each byte `h = h * 33 + byte`; the bucket is `h % bucket_count`. Your vector from milestone 1 is still in the file.

## Objective
Implement hashing, collision chains and complete cleanup.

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

typedef struct Entry {
    char *key;
    int count;
    struct Entry *next;
} Entry;

typedef struct {
    Entry **buckets;
    size_t bucket_count;
    size_t size;
} Map;

int map_init(Map *m, size_t bucket_count) { (void)m; (void)bucket_count; return -1; }
int map_inc(Map *m, const char *key) { (void)m; (void)key; return -1; }
int map_get(const Map *m, const char *key) { (void)m; (void)key; return 0; }
void map_free(Map *m) { (void)m; }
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

typedef struct Entry {
    char *key;
    int count;
    struct Entry *next;
} Entry;

typedef struct {
    Entry **buckets;
    size_t bucket_count;
    size_t size;
} Map;

static unsigned long hash(const char *s) {
    unsigned long h = 5381;
    for (; *s; s++) h = h * 33 + (unsigned char)*s;
    return h;
}

int map_init(Map *m, size_t bucket_count) {
    m->buckets = calloc(bucket_count, sizeof *m->buckets);
    m->bucket_count = bucket_count;
    m->size = 0;
    return m->buckets ? 0 : -1;
}

/* Adds 1 to the count of key (inserting it with 1). Returns the new count, or -1 on failure. */
int map_inc(Map *m, const char *key) {
    Entry **slot = &m->buckets[hash(key) % m->bucket_count];
    for (Entry *e = *slot; e; e = e->next) {
        if (strcmp(e->key, key) == 0) return ++e->count;
    }
    Entry *e = malloc(sizeof *e);
    if (!e) return -1;
    e->key = malloc(strlen(key) + 1);
    if (!e->key) { free(e); return -1; }
    strcpy(e->key, key);
    e->count = 1;
    e->next = *slot;
    *slot = e;
    m->size++;
    return 1;
}

int map_get(const Map *m, const char *key) {
    for (Entry *e = m->buckets[hash(key) % m->bucket_count]; e; e = e->next) {
        if (strcmp(e->key, key) == 0) return e->count;
    }
    return 0;
}

void map_free(Map *m) {
    for (size_t i = 0; i < m->bucket_count; i++) {
        Entry *e = m->buckets[i];
        while (e) {
            Entry *next = e->next;
            free(e->key);
            free(e);
            e = next;
        }
    }
    free(m->buckets);
    m->buckets = NULL;
    m->size = 0;
}
```

## Explanation
The hash picks a bucket; collisions simply share a short linked list, which stays short when the number of buckets is proportional to the number of keys. Each entry owns a copy of its key, so `map_free` releases keys, entries and finally the bucket array.

## Hints
1. `calloc(bucket_count, sizeof *m->buckets)` gives zeroed (NULL) buckets.
2. In `map_inc`, walk the list with `strcmp`; if not found, `malloc` an `Entry`, copy the key and push it at the head.
3. In `map_free`, save `next` before freeing each entry.

## Tests
```test name="Counting with collisions"
@@append
int main(void) {
    Map m;
    map_init(&m, 2);   /* only 2 buckets: collisions are guaranteed */
    const char *words[] = {"cat", "dog", "cat", "emu", "dog", "cat", "yak"};
    for (int i = 0; i < 7; i++) map_inc(&m, words[i]);
    printf("cat=%d dog=%d emu=%d yak=%d owl=%d size=%zu\n", map_get(&m, "cat"), map_get(&m, "dog"), map_get(&m, "emu"), map_get(&m, "yak"), map_get(&m, "owl"), m.size);
    map_free(&m);
    printf("freed %s\n", m.buckets ? "?" : "ok");
    return 0;
}
@@expect
cat=3 dog=2 emu=1 yak=1 owl=0 size=4
freed ok
```
```test name="Vector still works" hidden
@@append
int main(void) {
    StrVec v; vec_init(&v); vec_push(&v, "a"); vec_push(&v, "b");
    printf("%zu %s\n", v.size, vec_get(&v, 1));
    vec_free(&v);
    return 0;
}
@@expect
2 b
```
