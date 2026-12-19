---
id: c-ex-leaderboard
title: Leaderboard
kind: write
difficulty: intermediate
runtime: c
lesson: c-structs
skills: c-structs
---
## Description
Read `n`, then `n` lines `name points` (names have at most 31 characters and no spaces). Print the players sorted by points (highest first), ties alphabetically by name, numbered from 1:

```text
1. Ada 95
2. Alan 81
3. Linus 81
```

## Objective
Store records in an array of structs and sort them with `qsort`.

## Starter
```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char name[32];
    int points;
} Player;

int main(void) {
    int n;
    if (scanf("%d", &n) != 1) return 1;
    Player players[100];
    for (int i = 0; i < n; i++) scanf("%31s %d", players[i].name, &players[i].points);
    for (int i = 0; i < n; i++) printf("%d. %s %d\n", i + 1, players[i].name, players[i].points);
    return 0;
}
```

## Solution
```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char name[32];
    int points;
} Player;

static int compare(const void *a, const void *b) {
    const Player *x = a, *y = b;
    if (x->points != y->points) return y->points - x->points;
    return strcmp(x->name, y->name);
}

int main(void) {
    int n;
    if (scanf("%d", &n) != 1 || n < 0 || n > 100) return 1;
    Player players[100];
    for (int i = 0; i < n; i++) {
        if (scanf("%31s %d", players[i].name, &players[i].points) != 2) return 1;
    }
    qsort(players, (size_t)n, sizeof players[0], compare);
    for (int i = 0; i < n; i++) printf("%d. %s %d\n", i + 1, players[i].name, players[i].points);
    return 0;
}
```

## Explanation
`qsort` calls `compare` with pointers to two `Player`s. Returning `y->points - x->points` sorts descending; `strcmp` breaks ties alphabetically. `%31s` prevents writing more than 31 characters plus the terminator into `name`.

## Hints
1. Write `static int compare(const void *a, const void *b)` and cast to `const Player *`.
2. Points descending: `y->points - x->points`; ties: `strcmp(x->name, y->name)`.
3. Call `qsort(players, n, sizeof players[0], compare)`.

## Tests
```test name="Ties"
@@stdin
3
Linus 81
Ada 95
Alan 81
@@expect
1. Ada 95
2. Alan 81
3. Linus 81
```
```test name="Already sorted" hidden
@@stdin
2
Zed 10
Amy 5
@@expect
1. Zed 10
2. Amy 5
```
