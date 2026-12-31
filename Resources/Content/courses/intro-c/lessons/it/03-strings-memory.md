## Le stringhe sono array di char

Il C non ha un tipo stringa. Una stringa è un array di `char` che termina con il **carattere nullo** `'\0'`. Le funzioni di `<string.h>` scorrono i byte finché non lo trovano.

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

- `strlen` conta i caratteri prima di `'\0'`; `sizeof` di un array conta i byte, compreso quello.
- Confronta le stringhe con `strcmp` (0 significa uguali), mai con `==` (confronta gli indirizzi).
- Preferisci `snprintf` a `strcpy`/`sprintf`: non scrive mai oltre il buffer.

## L'heap: malloc e free

Le variabili locali vivono sullo **stack** e spariscono quando la funzione termina. La memoria che chiedi con `malloc` vive sull'**heap** finché non la liberi con `free`. È così che il C costruisce dati la cui dimensione si conosce solo a runtime.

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

Per ingrandire un buffer, `realloc(ptr, nuovaDimensione)` restituisce un blocco più grande (eventualmente spostato). Assegna sempre prima il risultato a una variabile temporanea, così non perdi il puntatore originale se fallisce.

> [!MISTAKE] I tre bug classici dell'heap
> **Leak**: dimenticare `free`. **Use after free**: leggere la memoria dopo averla liberata. **Double free**: chiamare `free` due volte. Tutti e tre sono comportamento indefinito; strumenti come AddressSanitizer (`-fsanitize=address`) li trovano.

```quiz id=c-mem-q1 type=predict skill=c-memory lang=c
? Che cosa stampa?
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
> L'array ha 10 byte; la stringa al suo interno ha 5 caratteri, l'ultimo dei quali è 'e'.
```

```quiz id=c-mem-q2 type=multiple skill=c-memory
? Quali sono bug?
+ Restituire da una funzione l'indirizzo di un array locale
+ Usare un puntatore dopo averlo passato a `free`
- Chiamare `free(NULL)`
+ Copiare una stringa di 20 caratteri in `char buf[10]` con `strcpy`
> `free(NULL)` per definizione non fa nulla; gli altri corrompono o leggono memoria non valida.
```

```exercise
c-ex-word-tools
```

> [!SUMMARY]
> - Le stringhe sono array di char terminati da `'\0'`; confrontale con `strcmp`, costruiscile con `snprintf`.
> - La memoria di `malloc` vive fino a `free`; controlla il NULL e libera esattamente una volta.
> - Buffer overflow, leak e use-after-free sono i bug che il C non trova per te.
