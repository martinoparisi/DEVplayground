## Structs group related data

A `struct` defines a new type made of named fields. `typedef` gives it a short name. Access fields with `.`, or with `->` through a pointer.

```c
#include <stdio.h>
#include <string.h>

typedef struct {
    char name[32];
    int year;
    double rating;
} Movie;

void rate(Movie *m, double stars) {   // pointer: modify the caller's struct
    m->rating = stars;                // same as (*m).rating
}

int main(void) {
    Movie m = {"Metropolis", 1927, 0.0};
    rate(&m, 4.5);
    printf("%s (%d): %.1f\n", m.name, m.year, m.rating);

    Movie copy = m;                   // structs are copied by value
    strcpy(copy.name, "Copy");
    printf("%s / %s\n", m.name, copy.name);
    return 0;
}
```

## Sorting with qsort

The standard library's `qsort` sorts any array. You give it a **comparison function** that receives pointers to two elements and returns negative, zero or positive:

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { const char *name; int score; } Player;

static int by_score_desc(const void *a, const void *b) {
    const Player *x = a, *y = b;
    if (x->score != y->score) return y->score - x->score;
    return strcmp(x->name, y->name);
}

int main(void) {
    Player team[] = {{"Linus", 81}, {"Ada", 95}, {"Alan", 81}};
    size_t n = sizeof team / sizeof team[0];
    qsort(team, n, sizeof team[0], by_score_desc);
    for (size_t i = 0; i < n; i++) printf("%s %d\n", team[i].name, team[i].score);
    return 0;
}
```

## Files

`fopen` returns a `FILE *` (or NULL on failure); `fprintf`/`fgets` write and read; `fclose` releases it. In the playground, programs may create files only in their own temporary folder:

```c
#include <stdio.h>

int main(void) {
    FILE *out = fopen("notes.txt", "w");
    if (!out) { perror("fopen"); return 1; }
    fprintf(out, "first line\nsecond line\n");
    fclose(out);

    FILE *in = fopen("notes.txt", "r");
    if (!in) { perror("fopen"); return 1; }
    char line[64];
    int number = 1;
    while (fgets(line, sizeof line, in)) {     // keeps the '\n'
        printf("%d: %s", number++, line);
    }
    fclose(in);
    return 0;
}
```

`perror` prints a readable reason (such as "No such file or directory") from `errno`.

```quiz id=c-struct-q1 type=single skill=c-structs
? `Movie *p = &m;` — which expressions read the year?
+ `p->year` and `(*p).year`
- `p.year` only
- `*p.year`
- `&p->year`
> `->` dereferences and selects in one step; `*p.year` parses as `*(p.year)`.
```

```quiz id=c-struct-q2 type=predict skill=c-structs lang=c
? What does this print?
~~~
#include <stdio.h>
typedef struct { int x, y; } Point;
void move(Point p) { p.x += 10; }
void movePtr(Point *p) { p->y += 10; }
int main(void) {
    Point a = {1, 2};
    move(a);
    movePtr(&a);
    printf("%d %d\n", a.x, a.y);
    return 0;
}
~~~
= 1 12
> `move` changes a copy; `movePtr` changes the original through the pointer.
```

```exercise
c-ex-leaderboard
```

> [!SUMMARY]
> - `struct` + `typedef` define record types; use `->` through pointers.
> - `qsort` sorts anything given a comparison function.
> - `fopen`/`fgets`/`fprintf`/`fclose` handle files; always check `fopen` for NULL.
