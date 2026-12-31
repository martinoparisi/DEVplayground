## Compilato, non interpretato

Il C è **compilato**: un compilatore (qui `clang` di Apple) traduce l'intero file sorgente in codice macchina *prima* che qualcosa venga eseguito. Premi **Provalo** — la console mostra un tempo di compilazione separato e poi l'esecuzione.

```c
#include <stdio.h>

int main(void) {
    printf("Hello from C!\n");
    return 0;
}
```

- `#include <stdio.h>` porta le dichiarazioni delle funzioni standard di input/output come `printf`.
- Ogni programma parte da `main`. Restituire `0` dice al sistema operativo «successo».
- Le istruzioni terminano con `;` e i blocchi usano `{ }`. `\n` è un a capo — `printf` non lo aggiunge per te.

## Tipi statici

Ogni variabile ha un tipo fissato al momento della compilazione:

```c
#include <stdio.h>

int main(void) {
    int lessons = 16;
    double hours = 4.5;
    char grade = 'A';
    const char *name = "Ada";

    printf("%s finished %d lessons in %.1f hours (grade %c)\n", name, lessons, hours, grade);
    printf("int division: %d, double division: %.2f\n", 7 / 2, 7 / 2.0);
    return 0;
}
```

`printf` usa gli **specificatori di formato**: `%d` int, `%f` double (`%.1f` = un decimale), `%c` char, `%s` stringa. Sbagliarli è un bug classico — il compilatore ti avvisa (qui `-Wall` è attivo). La divisione intera tronca: `7 / 2` fa `3`.

```quiz id=c-intro-q1 type=predict skill=c-basics lang=c
? Che cosa stampa?
~~~
#include <stdio.h>
int main(void) {
    int a = 17, b = 5;
    printf("%d %d %.1f\n", a / b, a % b, (double)a / b);
    return 0;
}
~~~
= 3 2 3.4
> Divisione intera e resto, poi una conversione a double per la divisione reale.
```

## Input e controllo del flusso

`scanf` legge input formattato dentro le variabili; `&n` passa l'**indirizzo** della variabile perché `scanf` possa scriverci dentro (i puntatori arrivano più avanti). `if`, `while` e `for` sono proprio come in JavaScript:

```c stdin="5"
#include <stdio.h>

int main(void) {
    int n;
    if (scanf("%d", &n) != 1) {
        printf("not a number\n");
        return 1;
    }
    long factorial = 1;
    for (int i = 2; i <= n; i++) {
        factorial *= i;
    }
    printf("%d! = %ld\n", n, factorial);
    return 0;
}
```

`scanf` restituisce quanti valori ha letto — controllalo sempre.

## Quando le cose vanno storte

Gli errori di compilazione fermano il programma prima che parta e indicano una riga. I crash a runtime in C sono spesso bruschi: un **segmentation fault** significa che il programma ha toccato memoria che non gli appartiene.

```c error
#include <stdio.h>

int main(void) {
    int numbers[3] = {1, 2, 3};
    int *p = NULL;
    printf("%d\n", numbers[0]);
    printf("%d\n", *p);
    return 0;
}
```

Dev Playground riporta il segnale del crash (`SIGSEGV`) invece di un messaggio amichevole: il C non controlla per te gli accessi alla memoria. Questo potere e questo pericolo sono proprio l'argomento dei moduli successivi su puntatori e memoria.

```quiz id=c-intro-q2 type=single skill=c-basics
? Perché `scanf("%d", &n)` usa `&`?
+ Passa l'indirizzo di `n` così scanf può memorizzarci il valore
- Converte n in una stringa
- È un AND logico
> Le funzioni ricevono copie dei valori; per modificare una variabile ne passi l'indirizzo.
```

```quiz id=c-intro-q3 type=truefalse skill=c-basics
? Il C controlla i limiti degli array a runtime e dà un errore per `numbers[10]` su un array di 3 elementi.
= false
> L'accesso fuori dai limiti è comportamento indefinito: può andare in crash, stampare spazzatura o sembrare funzionare.
```

```exercise
c-ex-sum-average
```

> [!SUMMARY]
> - Il C è compilato; i programmi partono da `main` e restituiscono 0 in caso di successo.
> - Le variabili hanno tipi fissi; `printf` richiede specificatori di formato corrispondenti.
> - `scanf("%d", &x)` legge l'input — controlla il valore restituito.
> - Gli errori di memoria vanno in crash con segnali come SIGSEGV; il C si fida del programmatore.
