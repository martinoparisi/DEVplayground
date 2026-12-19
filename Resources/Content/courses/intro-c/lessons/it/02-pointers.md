## Indirizzi e puntatori

Ogni variabile vive a un **indirizzo** in memoria. Un **puntatore** è una variabile che memorizza un indirizzo. `&x` dà l'indirizzo di `x`; `*p` segue un puntatore fino al valore a cui punta (**dereferenziazione**).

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

I puntatori sono il modo in cui le funzioni C modificano le variabili di chi le chiama. Il C passa gli argomenti **per valore**, quindi una funzione riceve copie — a meno che tu non passi degli indirizzi:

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

## Gli array decadono in puntatori

Il nome di un array usato in un'espressione diventa un puntatore al suo primo elemento. `a[i]` è definito come `*(a + i)`: l'aritmetica dei puntatori si muove in unità della dimensione dell'elemento, non in byte.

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

> [!WARNING] Gli array non conoscono la propria lunghezza
> Dentro `sum`, `values` è solo un puntatore: `sizeof values` vale 8, non la dimensione dell'array. Passa sempre la lunghezza insieme al puntatore.

## NULL e puntatori pendenti

`NULL` significa «non punta da nessuna parte». Dereferenziarlo provoca un crash (SIGSEGV). Peggio ancora, un puntatore a una variabile che non esiste più — come una variabile locale di una funzione che è già terminata — è **pendente** (dangling): può sembrare funzionare e poi corrompere la memoria più tardi. Non restituire mai l'indirizzo di una variabile locale.

```quiz id=c-ptr-q1 type=predict skill=c-pointers lang=c
? Che cosa stampa?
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
> `p` punta ad `a[1]`, quindi `p[1]` è `a[2]`; la sottrazione tra puntatori dà una distanza in elementi.
```

```quiz id=c-ptr-q2 type=single skill=c-pointers
? Una funzione deve cambiare l'`int count` di chi la chiama. Quale tipo di parametro usi?
+ `int *count`
- `int count`
- `const int *count`
- `int count[]` con `sizeof`
> Passa l'indirizzo e scrivi attraverso il puntatore.
```

```exercise
c-ex-reverse
```

> [!SUMMARY]
> - `&x` è un indirizzo, `*p` dereferenzia; i puntatori permettono alle funzioni di modificare i dati di chi le chiama.
> - `a[i]` equivale a `*(a + i)`; gli array passati alle funzioni diventano puntatori — passa anche la lunghezza.
> - Non dereferenziare mai NULL e non tenere puntatori a variabili che non esistono più.
