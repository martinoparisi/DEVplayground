## Perché i cicli

Stampare i numeri da 1 a 1000 con mille righe di `print` sarebbe assurdo. Un **ciclo** ripete un blocco di codice. Python ne ha due tipi: `for` ripete una volta per ogni elemento di una sequenza, e `while` ripete finché una condizione resta vera.

## for e range

`range(n)` produce gli interi `0, 1, …, n-1`. Un ciclo `for` lega una variabile a ciascun valore a turno ed esegue il blocco:

```python
for i in range(5):
    print("Round", i)
```

`range` accetta fino a tre argomenti: `range(start, stop, step)`. Il **valore di stop non è mai incluso**:

```python
for n in range(2, 11, 2):
    print(n, end=" ")
print()
for n in range(5, 0, -1):
    print(n, end=" ")
print("Liftoff!")
```

`for` funziona con qualsiasi sequenza, non solo con i numeri: le stringhe producono i loro caratteri, e le liste (prossimo modulo) i loro elementi:

```python
for letter in "Python":
    print(letter.upper(), end=" ")
print()
```

```quiz id=py-loop-q1 type=predict skill=py-loops
? Che cosa stampa?
~~~
for i in range(1, 10, 3):
    print(i, end=",")
print()
~~~
= 1,4,7,
> Parte da 1 e aggiunge 3 ogni volta: 1, 4, 7. Il valore successivo, 10, raggiunge lo stop ed è escluso.
```

## Lo schema dell'accumulatore

Una forma molto comune: parti da un valore iniziale **prima** del ciclo, aggiornalo **dentro** il ciclo, usalo **dopo**.

```python
total = 0
for n in range(1, 101):
    total += n
print("Sum of 1..100 =", total)
```

Lo stesso schema conta le cose (`count += 1` quando vale una condizione), trova massimi (`if x > best: best = x`) o costruisce stringhe.

> [!MISTAKE] Azzerare l'accumulatore dentro il ciclo
> Mettere `total = 0` dentro il ciclo lo azzera a ogni iterazione, così il risultato riflette solo l'ultimo elemento. Inizializza gli accumulatori *prima* del ciclo.

## Cicli while

Usa `while` quando non sai in anticipo quante ripetizioni servono — per esempio, ripetere finché un valore raggiunge un obiettivo:

```python
balance = 1000.0
years = 0
while balance < 2000:
    balance *= 1.05
    years += 1
print(f"Doubled after {years} years: {balance:.2f}")
```

La condizione viene controllata **prima** di ogni iterazione. Qualcosa dentro il ciclo deve prima o poi renderla falsa; altrimenti il ciclo non finisce mai.

```python error
count = 0
while count < 3:
    print("This runs forever")
```

Dev Playground ferma questo esempio quando raggiunge il limite di output o di tempo. Il bug: `count` non cambia mai. Aggiungere `count += 1` dentro il ciclo lo corregge.

## break e continue

- `break` esce subito dal ciclo.
- `continue` salta il resto dell'iterazione corrente e passa alla successiva.

```python
for n in range(1, 20):
    if n % 2 == 0:
        continue          # skip even numbers
    if n > 9:
        break             # stop completely
    print(n, end=" ")
print()
```

Un idioma comune combina `while True` con `break` per ripetere finché non arriva un input valido:

```python stdin="abc\n-4\n12"
while True:
    text = input("Positive number: ")
    if text.isdigit() and int(text) > 0:
        break
    print("Try again")
print("Thanks:", text)
```

```quiz id=py-loop-q2 type=predict skill=py-loops
? Che cosa stampa?
~~~
total = 0
n = 1
while n <= 4:
    total += n * n
    n += 1
print(total)
~~~
= 30
> 1 + 4 + 9 + 16 = 30.
```

```quiz id=py-loop-q3 type=single skill=py-loops
? Devi continuare a chiedere una password finché non corrisponde. Quale ciclo è più adatto?
- `for i in range(3):`
+ `while True:` con `break` quando corrisponde
- Un ciclo `for` sui caratteri della password
> Il numero di tentativi non è noto in anticipo, quindi un ciclo `while` (con `break` in caso di successo) è la scelta naturale. Usa `for` con `range` quando *vuoi* un limite fisso di tentativi.
```

## Cicli annidati

Un ciclo dentro un altro esegue completamente il ciclo interno per ogni iterazione di quello esterno — utile per griglie e tabelle:

```python
for row in range(1, 4):
    for col in range(1, 4):
        print(f"{row * col:3}", end="")
    print()
```

```exercise
py-ex-fizzbuzz
```

```exercise
py-ex-digit-sum
```

> [!SUMMARY]
> - `for x in range(start, stop, step)` ripete un numero noto di volte; `stop` è escluso.
> - `while condizione:` ripete finché la condizione diventa falsa — assicurati che prima o poi lo diventi.
> - Schema dell'accumulatore: inizializza prima, aggiorna dentro, usa dopo.
> - `break` esce da un ciclo; `continue` passa all'iterazione successiva.
