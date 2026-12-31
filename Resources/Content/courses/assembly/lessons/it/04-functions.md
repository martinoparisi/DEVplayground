## La convenzione di chiamata

Funzioni scritte separatamente possono chiamarsi a vicenda perché seguono tutte le stesse regole — la convenzione di chiamata **AAPCS64** (con piccole variazioni di Apple):

- Gli argomenti vanno in `x0`–`x7`; il risultato torna in `x0`.
- `bl etichetta` salta alla funzione e memorizza l'indirizzo di ritorno in `x30` (il link register). `ret` torna a `x30`.
- `x0`–`x18` possono essere sovrascritti dalla funzione chiamata («caller-saved»). `x19`–`x28` vanno ripristinati prima di tornare («callee-saved»).
- `sp` deve restare allineato a 16 byte.

Una funzione **foglia** (che non chiama nulla) può semplicemente calcolare e fare `ret`:

```asm
.globl _main
.p2align 2
square:                 // long square(long x)
    mul x0, x0, x0
    ret

_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #12
    bl square           // x0 = 144
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "%ld\n"
```

## Stack frame

Una funzione che ne chiama un'altra sovrascrive `x30`, quindi deve salvarlo prima. Il **prologo** standard salva sullo stack il frame pointer e il link register; l'**epilogo** li ripristina:

```asm norun
    stp x29, x30, [sp, #-32]!   // push fp and lr, reserve 32 bytes
    mov x29, sp
    str x19, [sp, #16]          // save a callee-saved register we want to use
    ...
    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32     // pop and release
    ret
```

I valori che devono sopravvivere a una chiamata stanno nei registri callee-saved (`x19`…) o nello stack frame.

## Ricorsione

Con i frame, la ricorsione funziona e basta. Questo calcola i numeri di Fibonacci nel modo lento e ricorsivo:

```asm
.globl _main
.p2align 2
fib:                            // long fib(long n)
    cmp x0, #2
    b.lt base                   // fib(0) = 0, fib(1) = 1
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    mov x19, x0                 // keep n
    sub x0, x19, #1
    bl fib
    mov x20, x0                 // keep fib(n-1)
    sub x0, x19, #2
    bl fib
    add x0, x0, x20
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
base:
    ret

_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #20
    bl fib
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "fib(20) = %ld\n"
```

```quiz id=asm-fn-q1 type=multiple skill=asm-functions
? Quali affermazioni sulla convenzione di chiamata arm64 sono vere?
+ Il primo argomento viene passato in x0
+ Una funzione che ne chiama un'altra deve salvare x30 prima della chiamata
- Una funzione chiamata deve preservare x0–x7
+ `ret` torna all'indirizzo memorizzato in x30
> x0–x7 sono registri di argomenti/risultato e possono essere sovrascritti; x19–x28 vanno preservati.
```

```quiz id=asm-fn-q2 type=single skill=asm-functions
? Perché `fib` salva `x19` e `x20` prima di usarli?
+ Sono callee-saved: chi la chiama può contare sul fatto che i loro valori restino invariati
- Sono gli unici registri che sopravvivono a `bl`
- printf li richiede
> I registri callee-saved mantengono il loro valore tra le chiamate, quindi una funzione che li usa deve ripristinarli.
```

```exercise
asm-ex-factorial
```

> [!SUMMARY]
> - Argomenti in x0–x7, risultato in x0, indirizzo di ritorno in x30.
> - Le funzioni non foglia salvano fp/lr in un prologo e li ripristinano nell'epilogo.
> - Conserva i valori tra le chiamate nei registri callee-saved (x19–x28) o sullo stack.
