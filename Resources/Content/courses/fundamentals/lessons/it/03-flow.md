## Tre mattoni fondamentali

Ogni programma, per quanto grande, è costruito con tre modi di ordinare i passi:

1. **Sequenza** — fai questo, poi quello.
2. **Selezione** — fai questo *solo se* vale una condizione (if/else).
3. **Ripetizione** — fai questo *ancora e ancora* finché vale una condizione (cicli).

Negli anni '60 è stato dimostrato (il *teorema della programmazione strutturata*) che questi tre bastano per esprimere qualsiasi calcolo.

## La selezione in pseudocodice e in codice

Pseudocodice:

```text
if the password is correct
    show the dashboard
otherwise
    show an error and count the failed attempt
```

Python:

```python
password = "hunter2"
attempt = "hunter2"
failed = 0
if attempt == password:
    print("Dashboard")
else:
    print("Wrong password")
    failed = failed + 1
print("failed attempts:", failed)
```

Una condizione è un'espressione vera o falsa. Scegli condizioni che coprano **ogni** caso: cosa succede quando un valore è esattamente sul limite (`>=` o `>`)? I limiti sono il posto dove si nasconde la maggior parte dei bug di selezione.

```quiz id=fun-flow-q1 type=single skill=fun-flow
? La spedizione è gratuita per ordini da 50 € in su. Quale condizione è corretta?
- `total > 50`
+ `total >= 50`
- `total < 50`
- `total == 50`
> «Da 50 in su» include esattamente 50, quindi serve `>=`. Controllare i limiti è un'abitudine da costruire.
```

## Ripetizione e terminazione

Un ciclo, per essere corretto, ha bisogno di tre cose:

- **Inizializzazione** — lo stato prima della prima iterazione.
- **Avanzamento** — ogni iterazione si avvicina alla fine.
- **Condizione di terminazione** — prima o poi il ciclo si ferma.

```python
countdown = 3
while countdown > 0:
    print(countdown)
    countdown = countdown - 1
print("Go!")
```

Qui `countdown = 3` inizializza, `countdown - 1` fa avanzare e `countdown > 0` prima o poi diventa falsa. Togli la riga di avanzamento e il ciclo non finisce mai: un **ciclo infinito**.

```quiz id=fun-flow-q2 type=predict skill=fun-flow
? Che cosa stampa?
~~~
n = 10
steps = 0
while n != 1:
    if n % 2 == 0:
        n = n // 2
    else:
        n = 3 * n + 1
    steps = steps + 1
print(steps)
~~~
= 6
> 10 → 5 → 16 → 8 → 4 → 2 → 1: sei passi. (È la successione di Collatz: nessuno ha mai dimostrato che arrivi sempre a 1!)
```

## Combinare i mattoni

La logica reale annida i mattoni: un ciclo che contiene una decisione che contiene un'altra sequenza. L'indentazione (o le parentesi graffe in altri linguaggi) mostra l'annidamento.

```python
for hour in range(6, 24, 4):
    if hour < 12:
        greeting = "Good morning"
    elif hour < 18:
        greeting = "Good afternoon"
    else:
        greeting = "Good evening"
    print(hour, greeting)
```

```quiz id=fun-flow-q3 type=multiple skill=fun-flow
? Che cosa serve perché un ciclo `while` sia corretto? Seleziona tutte le risposte corrette.
+ La condizione prima o poi può diventare falsa
+ Il corpo del ciclo avanza verso quel momento
- Il ciclo deve contenere un `if`
> Senza un avanzamento verso una condizione falsa il ciclo non termina mai. Un `if` è facoltativo.
```

```exercise
fun-ex-countdown
```

> [!SUMMARY]
> - Sequenza, selezione e ripetizione bastano per esprimere qualsiasi algoritmo.
> - Verifica le condizioni ai loro limiti.
> - I cicli hanno bisogno di inizializzazione, avanzamento e condizione di terminazione.
