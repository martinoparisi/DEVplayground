## I problemi grandi sono tanti problemi piccoli

«Crea un'app per il budget» è troppo grande per scriverla direttamente. La **scomposizione** la divide in problemi più piccoli finché ognuno è facile: leggere i movimenti, classificarli, sommare ogni categoria, mostrare un report. Ogni pezzo si può poi scrivere, testare e capire da solo.

> [!DEFINITION] Scomposizione
> Dividere un problema in sottoproblemi, ognuno con un ingresso e un'uscita chiari, finché ciascuno è semplice da risolvere.

## Le funzioni sono l'unità di scomposizione

Nel codice ogni sottoproblema di solito diventa una **funzione**: riceve i dati come parametri e restituisce un risultato. Ecco «riporta la media dei voti e se lo studente è promosso» scomposto in tre funzioni:

```python
def average(grades):
    return sum(grades) / len(grades)

def passed(avg, threshold=6):
    return avg >= threshold

def report(name, grades):
    avg = average(grades)
    status = "passed" if passed(avg) else "failed"
    return f"{name}: {avg:.1f} ({status})"

print(report("Ada", [7, 8, 6]))
print(report("Bob", [5, 6, 4]))
```

Ogni funzione fa una sola cosa ed è facile da verificare da sola: `average([7, 8, 6])` deve dare 7.0 — puoi controllarlo prima di scrivere `report`.

## Progettazione top-down

Una strategia utile: scrivi prima i passi principali, come chiamate a funzioni che ancora non esistono, poi implementale una per una.

```text
main:
    transactions = read_transactions()
    totals = totals_by_category(transactions)
    print_report(totals)
```

Così resti concentrato su *cosa* succede prima che su *come*. Ogni riga diventa un problema più piccolo da risolvere.

```quiz id=fun-dec-q1 type=single skill=fun-decomposition
? Quale funzione è più facile da testare?
- Una funzione che legge l'input, calcola e stampa il risultato
+ Una funzione che riceve i valori come parametri e restituisce un risultato
- Una funzione che modifica diverse variabili globali
> Parametri in ingresso, valore restituito in uscita: puoi chiamarla con dati noti e confrontare il risultato, senza digitare input né leggere lo schermo.
```

## Testa in piccolo, poi combina

I bug costano meno quando li scopri in un pezzo piccolo. Dopo aver scritto una funzione, provala con qualche input, compresi i casi limite (lista vuota, zero, numeri negativi):

```python
def initials(full_name):
    return "".join(part[0].upper() for part in full_name.split())

print(initials("ada lovelace"))
print(initials("Grace Brewster Hopper"))
print(initials(""))
```

La stringa vuota restituisce un risultato vuoto invece di andare in errore: meglio saperlo *prima* di costruirci sopra.

```quiz id=fun-dec-q2 type=multiple skill=fun-decomposition
? Quali segnali indicano che una funzione andrebbe divisa? Seleziona tutte le risposte corrette.
+ Per descrivere cosa fa, il suo nome ha bisogno di una «e»
+ È difficile da testare senza digitare l'input a mano
- Ha una docstring
+ È molto lunga, con diverse sezioni scollegate
> Una funzione, un compito. Nomi con «e», corpi lunghi e miscugli non testabili di I/O e logica sono segnali per scomporre.
```

```quiz id=fun-dec-q3 type=predict skill=fun-decomposition
? Che cosa stampa?
~~~
def double(x):
    return x * 2

def add_one(x):
    return x + 1

print(add_one(double(5)), double(add_one(5)))
~~~
= 11 12
> L'ordine di composizione conta: add_one(10) = 11, double(6) = 12.
```

> [!SUMMARY]
> - Scomponi i problemi finché ogni pezzo è semplice.
> - Le funzioni con parametri e valore restituito sono mattoni testabili.
> - Progetta dall'alto verso il basso; testa dal basso verso l'alto, casi limite compresi.
