---
id: c-proj-index-3
title: "Word index 3/3: the program"
kind: project
difficulty: advanced
runtime: c
project: c-proj-word-index
skills: c-project
---
## Description
Write `main` using both structures:

1. read standard input character by character; a word is a run of ASCII letters, lower-cased (words longer than 63 letters are truncated);
2. count each word with the map; the first time a word is seen, also push it to a `StrVec`;
3. sort the vector with `qsort` by count (highest first), ties alphabetically;
4. print the top 5 as `word count`, then `N distinct words`;
5. free everything.

## Objective
Combine your data structures into a complete, leak-free program.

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

int main(void) {
    return 0;
}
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

static const Map *sort_map;

static int by_count_then_word(const void *a, const void *b) {
    const char *x = *(char *const *)a, *y = *(char *const *)b;
    int cx = map_get(sort_map, x), cy = map_get(sort_map, y);
    if (cx != cy) return cy - cx;
    return strcmp(x, y);
}

int main(void) {
    Map counts;
    StrVec words;
    if (map_init(&counts, 64) != 0) return 1;
    vec_init(&words);

    char buffer[64];
    size_t length = 0;
    int c;
    do {
        c = getchar();
        if (c != EOF && ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'))) {
            if (length < sizeof buffer - 1) buffer[length++] = (char)(c >= 'A' && c <= 'Z' ? c - 'A' + 'a' : c);
        } else if (length > 0) {
            buffer[length] = '\0';
            length = 0;
            if (map_inc(&counts, buffer) == 1 && vec_push(&words, buffer) != 0) return 1;
        }
    } while (c != EOF);

    sort_map = &counts;
    qsort(words.items, words.size, sizeof words.items[0], by_count_then_word);
    for (size_t i = 0; i < words.size && i < 5; i++) printf("%s %d\n", words.items[i], map_get(&counts, words.items[i]));
    printf("%zu distinct words\n", counts.size);

    vec_free(&words);
    map_free(&counts);
    return 0;
}
```

## Explanation
The map answers "how many times?", the vector keeps the list of distinct words to sort. `qsort`'s comparator can't receive extra arguments, so it reads the counts through a file-scope pointer set just before sorting.

## Hints
1. Accumulate letters in a small buffer and finish a word at every non-letter (and at EOF).
2. `map_inc` returns 1 for a new word: that's when you `vec_push` it.
3. Compare counts first, then `strcmp` — the comparator receives pointers to `char *`.

## Tests
```test name="Top words"
@@stdin
The cat and the hat. The CAT sat; a hat, a bat!
And then: the end.
@@expect
the 4
a 2
and 2
cat 2
hat 2
9 distinct words
```
```test name="Few words" hidden
@@stdin
zebra apple
@@expect
apple 1
zebra 1
2 distinct words
```
