## Che cos'è lo «stato»

In ogni momento, mentre un programma gira, le sue variabili contengono certi valori. Quell'istantanea è lo **stato** del programma. Ogni istruzione legge lo stato, lo cambia, o entrambe le cose. Capire un programma significa capire come evolve il suo stato.

```python
balance = 100
balance = balance - 30
fee = 2
balance = balance - fee
print(balance)
```

Dopo la riga 1 lo stato è `balance = 100`. Dopo la riga 2 è `70`. La riga 3 aggiunge `fee = 2`. La riga 4 porta `balance` a 68.

## Tabelle di traccia

Una **tabella di traccia** registra lo stato dopo ogni passo. È lo strumento più efficace per capire codice che non conosci — e per trovare i bug. Le colonne sono le variabili; ogni riga è un passo.

```python
a = 3
b = 5
a = a + b
b = a - b
a = a - b
print(a, b)
```

| Passo | a | b |
|------|---|---|
| `a = 3` | 3 | — |
| `b = 5` | 3 | 5 |
| `a = a + b` | 8 | 5 |
| `b = a - b` | 8 | 3 |
| `a = a - b` | 5 | 3 |

Il programma scambia `a` e `b` con l'aritmetica. La traccia rivela il trucco che la sola lettura nasconde.

```quiz id=fun-state-q1 type=predict skill=fun-state
? Traccialo, poi scrivi l'output.
~~~
x = 2
y = x * 3
x = y - x
y = y + x
print(x, y)
~~~
= 4 10
> x=2, y=6, poi x = 6 − 2 = 4, poi y = 6 + 4 = 10.
```

## Lo stato dentro i cicli

I cicli sono il punto in cui tracciare conviene di più, perché le stesse righe cambiano lo stato ancora e ancora:

```python
total = 0
count = 0
for value in [4, 8, 15]:
    total = total + value
    count = count + 1
print(total / count)
```

| Iterazione | value | total | count |
|-----------|-------|-------|-------|
| inizio | — | 0 | 0 |
| 1 | 4 | 4 | 1 |
| 2 | 8 | 12 | 2 |
| 3 | 15 | 27 | 3 |

La media finale è 27 / 3 = 9.0.

> [!MISTAKE] Tirare a indovinare invece di tracciare
> Quando l'output ti sorprende, non cambiare il codice a caso. Scrivi lo stato passo per passo finché la realtà e le tue aspettative divergono: quella riga è dove si trova il bug o il malinteso.

```quiz id=fun-state-q2 type=predict skill=fun-state
? Che cosa stampa?
~~~
n = 1
for i in range(4):
    n = n * 2
print(n)
~~~
= 16
> Il ciclo gira quattro volte: 1 → 2 → 4 → 8 → 16.
```

```quiz id=fun-state-q3 type=single skill=fun-state
? Perché una tabella di traccia è utile quando si cerca un bug?
- Fa girare il programma più velocemente
+ Mostra esattamente dove lo stato reale smette di corrispondere a quello che ti aspettavi
- Corregge automaticamente gli errori di sintassi
> Confrontare passo per passo lo stato atteso con quello reale individua il primo passo sbagliato.
```

> [!PRACTICE] Tracciare da professionisti
> I debugger degli IDE mostrano i valori delle variabili mentre esegui il codice passo passo: una tabella di traccia automatica. La versione con `print` che usi qui funziona ovunque, anche sui server e nei test.

> [!SUMMARY]
> - Lo stato è l'insieme dei valori attuali delle variabili di un programma.
> - Ogni istruzione legge e/o modifica lo stato.
> - Le tabelle di traccia registrano lo stato passo per passo e rivelano le sorprese.
