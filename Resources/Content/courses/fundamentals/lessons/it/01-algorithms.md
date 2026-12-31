## Istruzioni senza tirare a indovinare

Immagina di spiegare come si prepara il tè a qualcuno che segue ogni parola alla lettera e non sa nulla. «Fai bollire l'acqua» è già troppo vago: in cosa? quanta? quando è «bollita»? Il computer è proprio quel lettore letterale. Programmare è l'arte di scrivere istruzioni così precise da non lasciare nulla all'interpretazione.

Un **algoritmo** è un elenco finito e ordinato di passi non ambigui che risolve un problema. Contano tre proprietà:

- **Non ambiguo** — ogni passo ha un solo significato.
- **Ordinato** — è chiaro quale passo viene dopo.
- **Finito** — prima o poi si ferma con un risultato.

> [!DEFINITION] Algoritmo
> Una procedura precisa, passo per passo, che prende dei dati in ingresso, li trasforma e produce un risultato in un numero finito di passi.

## Dal vago al preciso

«Trova il numero più grande di una lista» sembra chiaro a una persona. Come algoritmo diventa:

1. Ricorda il primo numero come *il più grande finora*.
2. Per ciascuno dei numeri rimanenti: se è maggiore del più grande finora, ricorda lui al suo posto.
3. Quando i numeri sono finiti, il più grande finora è la risposta.

Questo è **pseudocodice**: linguaggio naturale strutturato e preciso. Tradotto in Python è quasi riga per riga:

```python
numbers = [12, 45, 7, 45, 31]
largest = numbers[0]
for n in numbers[1:]:
    if n > largest:
        largest = n
print(largest)
```

> [!TIP] Prima scrivi i passi
> Prima di scrivere codice, scrivi i passi in linguaggio naturale. Se non riesci a spiegare l'algoritmo a parole, non lo spiegherà nemmeno il codice.

```quiz id=fun-alg-q1 type=multiple skill=fun-algorithms
? Quali problemi ha l'istruzione «ripeti finché non sembra finito»? Seleziona tutte le risposte corrette.
+ «Sembra finito» è ambiguo
+ Potrebbe non terminare mai
- È troppo corta
> Un algoritmo ha bisogno di una condizione di arresto precisa. «Sembra finito» significa cose diverse per lettori diversi e potrebbe non diventare mai vero.
```

## Interpreti e compilatori

I computer eseguono **codice macchina**: istruzioni numeriche per il processore. I linguaggi che leggono le persone vanno tradotti:

- Un **compilatore** traduce l'intero programma in codice macchina (o in un'altra forma di livello più basso) *prima* che venga eseguito. C, C++, Rust, Go e Swift funzionano così. Molti errori emergono in fase di compilazione.
- Un **interprete** legge il programma e lo esegue direttamente, istruzione dopo istruzione. Python e JavaScript di solito si usano così (con un passo di compilazione interno in bytecode o codice compilato JIT).

In Dev Playground li vedi entrambi: Python parte subito, mentre un programma C mostra un tempo di *compilazione* separato prima di essere eseguito.

```quiz id=fun-alg-q2 type=single skill=fun-algorithms
? Un programma C ha un errore di tipo alla riga 40. Quando viene segnalato?
+ Quando il compilatore traduce il programma, prima che venga eseguito qualsiasi cosa
- Quando l'esecuzione arriva alla riga 40
- Mai: il C ignora gli errori di tipo
> I linguaggi compilati controllano prima l'intero programma: il programma non parte finché non compila.
```

## Stesso algoritmo, tanti linguaggi

L'algoritmo è l'idea; il linguaggio è solo il modo in cui lo scrivi. Ecco l'algoritmo del *numero più grande* in JavaScript:

```javascript
const numbers = [12, 45, 7, 45, 31];
let largest = numbers[0];
for (const n of numbers.slice(1)) {
  if (n > largest) largest = n;
}
console.log(largest);
```

La sintassi cambia; i passi sono identici. Per questo imparare a ragionare per algoritmi è una competenza che si porta da un linguaggio all'altro.

```quiz id=fun-alg-q3 type=truefalse skill=fun-algorithms
? Un algoritmo è legato a un solo linguaggio di programmazione.
= false
> Gli algoritmi sono idee indipendenti dal linguaggio. Qualsiasi linguaggio di uso generale può esprimerli.
```

```exercise
fun-ex-max-of-three
```

> [!SUMMARY]
> - Un algoritmo è un elenco di passi non ambigui, ordinati e finiti.
> - Scrivi lo pseudocodice prima del codice.
> - I compilatori traducono prima dell'esecuzione; gli interpreti eseguono un'istruzione alla volta.
> - Lo stesso algoritmo si può scrivere in qualsiasi linguaggio.
