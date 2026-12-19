## Sotto il C

Un compilatore trasforma il C in **istruzioni macchina**. Il linguaggio assembly è la forma leggibile da un essere umano di quelle istruzioni. Impararlo spiega che cosa sono davvero i puntatori, perché certo codice è veloce, e che cosa significa un rapporto di crash. Queste lezioni usano **AArch64** (detto anche arm64), il set di istruzioni dei Mac con Apple Silicon e della maggior parte dei telefoni.

## Registri

La CPU calcola sui **registri**: minuscoli spazi di memoria molto veloci dentro il processore.

| Registro | Uso |
|----------|-----|
| `x0`–`x7` | argomenti delle funzioni e valore di ritorno (`x0`) |
| `x8`–`x15` | temporanei («scratch»), possono essere distrutti dalle chiamate |
| `x19`–`x28` | devono essere preservati da qualsiasi funzione che li usi |
| `x29` (fp), `x30` (lr) | frame pointer e link (indirizzo di ritorno) |
| `sp` | stack pointer |

Ogni registro `x` contiene 64 bit; `w0` sono i 32 bit inferiori di `x0`.

## Le tue prime istruzioni

Le istruzioni hanno la forma `op destinazione, sorgente1, sorgente2`. Questo programma calcola `(7 + 5) * 3 - 4` e lo stampa con il `printf` della libreria C:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!   // save frame pointer and return address
    mov x29, sp

    mov x8, #7                  // x8 = 7
    add x8, x8, #5              // x8 = 12
    mov x9, #3
    mul x8, x8, x9              // x8 = 36 (mul only takes registers)
    sub x8, x8, #4              // x8 = 32

    sub sp, sp, #16             // room for printf's extra argument
    str x8, [sp]                // Apple arm64: variadic arguments go on the stack
    adrp x0, fmt@PAGE           // x0 = address of the format string
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16

    mov w0, #0                  // return 0
    ldp x29, x30, [sp], #16
    ret

.data
fmt: .asciz "result = %ld\n"
```

- `mov` copia un valore; `#7` è un **immediato** (una costante dentro l'istruzione).
- `add`/`sub` accettano un immediato come ultimo operando; `mul` richiede registri.
- `adrp` + `add …@PAGEOFF` costruisce l'indirizzo di un'etichetta in due passi, perché un'istruzione non può contenere un indirizzo completo a 64 bit.
- Su macOS, le funzioni C ricevono un trattino basso iniziale: `main` è `_main`, `printf` è `_printf`.

> [!NOTE] Il codice ripetitivo di printf
> Ogni esempio usa lo stesso schema per stampare: riserva 16 byte sullo stack, memorizza il valore in `[sp]`, metti la stringa di formato in `x0`, `bl _printf`, poi rilascia i 16 byte.

```quiz id=asm-reg-q1 type=single skill=asm-registers
? Dopo `mov x1, #10` e `sub x2, x1, #3`, che cosa c'è in `x2`?
+ 7
- 13
- 10
- 3
> `sub x2, x1, #3` calcola x1 − 3 e lo memorizza in x2; x1 resta invariato.
```

```quiz id=asm-reg-q2 type=truefalse skill=asm-registers
? Scrivere in `w0` cambia solo i 32 bit inferiori e mantiene i 32 bit superiori di `x0`.
= false
> Scrivere in un registro `w` azzera i 32 bit superiori del registro `x` corrispondente.
```

```exercise
asm-ex-arith
```

> [!SUMMARY]
> - I registri contengono i valori su cui lavora la CPU: da x0 a x30 più sp.
> - `mov`, `add`, `sub`, `mul` calcolano; gli immediati si scrivono `#n`.
> - Chiamare `printf` su arm64 di Apple mette gli argomenti variadici sullo stack.
