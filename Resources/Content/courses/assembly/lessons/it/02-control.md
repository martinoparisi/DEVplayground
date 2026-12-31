## Flag e salti condizionati

In assembly non esiste `if`. Al suo posto, `cmp a, b` sottrae `b` da `a`, butta via il risultato e imposta quattro **flag di condizione** (negativo, zero, riporto, overflow). Un salto condizionato `b.<cond> etichetta` salta poi solo se la condizione vale:

| Salto | Salta quando (dopo `cmp a, b`) |
|--------|------------------------------|
| `b.eq` / `b.ne` | a == b / a != b |
| `b.lt` / `b.le` | a < b / a <= b (con segno) |
| `b.gt` / `b.ge` | a > b / a >= b (con segno) |
| `b` | sempre |

`cbz x0, etichetta` («confronta e salta se zero») e `cbnz` combinano un confronto con zero e un salto.

## Dal C all'assembly

Questo ciclo in C somma i numeri da 1 a 10:

```c norun
long sum = 0;
for (long i = 1; i <= 10; i++) sum += i;
```

La versione assembly tiene `i` e `sum` nei registri e torna all'inizio finché `i <= 10`:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    mov x8, #0          // sum
    mov x9, #1          // i
loop:
    cmp x9, #10
    b.gt done           // if i > 10, leave the loop
    add x8, x8, x9      // sum += i
    add x9, x9, #1      // i++
    b loop
done:
    sub sp, sp, #16
    str x8, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16

    mov w0, #0
    ldp x29, x30, [sp], #16
    ret

.data
fmt: .asciz "sum = %ld\n"
```

## Selezione condizionata

Per le espressioni semplici `x = cond ? a : b`, AArch64 evita del tutto i salti con `csel`:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x8, #-15
    neg x9, x8                  // x9 = -x8
    cmp x8, #0
    csel x8, x9, x8, lt         // x8 = (x8 < 0) ? x9 : x8   → absolute value
    sub sp, sp, #16
    str x8, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "abs = %ld\n"
```

Il codice senza salti è spesso più veloce perché la CPU non deve prevedere da che parte andrà un salto.

```quiz id=asm-ctl-q1 type=single skill=asm-control
? Quale istruzione implementa `if (x0 == 0) goto skip;`?
+ `cbz x0, skip`
- `cmp x0, #0` seguito da `b.ne skip`
- `cbnz x0, skip`
- `b.eq x0, skip`
> `cbz` salta quando il registro vale zero; `b.ne` salterebbe nel caso opposto.
```

```quiz id=asm-ctl-q2 type=predict skill=asm-control lang=asm
? Che cosa stampa questo programma?
~~~
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x8, #1
    mov x9, #0
again:
    lsl x8, x8, #1
    add x9, x9, #1
    cmp x8, #100
    b.lt again
    sub sp, sp, #16
    str x9, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "%ld\n"
~~~
= 7
> `lsl #1` raddoppia x8: 2, 4, …, 128. Servono 7 raddoppi per arrivare a un valore ≥ 100.
```

```exercise
asm-ex-max
```

> [!SUMMARY]
> - `cmp` imposta i flag; `b.eq`, `b.lt`, `b.gt`… saltano in base a essi.
> - I cicli sono etichette più un salto condizionato all'indietro.
> - `csel` sceglie tra due registri senza salti.
