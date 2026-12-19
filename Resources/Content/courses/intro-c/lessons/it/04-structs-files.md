## Le struct raggruppano dati collegati

Una `struct` definisce un nuovo tipo fatto di campi con un nome. `typedef` le dà un nome breve. Si accede ai campi con `.`, oppure con `->` attraverso un puntatore.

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

## Ordinare con qsort

La funzione `qsort` della libreria standard ordina qualsiasi array. Le passi una **funzione di confronto** che riceve i puntatori a due elementi e restituisce un valore negativo, zero o positivo:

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

## File

`fopen` restituisce un `FILE *` (o NULL in caso di fallimento); `fprintf`/`fgets` scrivono e leggono; `fclose` lo rilascia. Nel playground i programmi possono creare file solo nella loro cartella temporanea:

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

`perror` stampa un motivo leggibile (come «No such file or directory») a partire da `errno`.

```quiz id=c-struct-q1 type=single skill=c-structs
? `Movie *p = &m;` — quali espressioni leggono l'anno?
+ `p->year` e `(*p).year`
- Solo `p.year`
- `*p.year`
- `&p->year`
> `->` dereferenzia e seleziona in un solo passo; `*p.year` viene letto come `*(p.year)`.
```

```quiz id=c-struct-q2 type=predict skill=c-structs lang=c
? Che cosa stampa?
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
> `move` cambia una copia; `movePtr` cambia l'originale attraverso il puntatore.
```

```exercise
c-ex-leaderboard
```

> [!SUMMARY]
> - `struct` + `typedef` definiscono tipi record; usa `->` attraverso i puntatori.
> - `qsort` ordina qualsiasi cosa, data una funzione di confronto.
> - `fopen`/`fgets`/`fprintf`/`fclose` gestiscono i file; controlla sempre che `fopen` non dia NULL.
