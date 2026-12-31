## Tre tipi di errore

| Tipo | Quando | Sintomo | Esempio |
|------|------|---------|---------|
| Errore di sintassi | Prima dell'esecuzione | Il programma non parte | Manca un `:` o una `)` |
| Errore di runtime | Durante l'esecuzione | Il programma si ferma con un'eccezione | Divisione per zero |
| Errore logico | Durante l'esecuzione | Risultato sbagliato, **nessun messaggio** | `>` al posto di `>=` |

Gli errori di sintassi e di runtime fanno rumore: il messaggio ti dice il tipo e la riga. Gli errori logici sono silenziosi — i più pericolosi, si trovano solo testando e tracciando.

## Leggi il messaggio, tutto

I messaggi di errore sono precisi. Questo ti dice la riga, l'operazione e i tipi coinvolti:

```python error
prices = [2.5, 3.0]
total = sum(prices)
print("Total: " + total)
```

`TypeError: can only concatenate str (not "float") to str` — una stringa e un numero decimale sono stati uniti con `+`. La correzione (una f-string, oppure `str(total)`) viene direttamente dal messaggio.

## Tracciare con print

Quando il risultato è sbagliato ma non c'è nessun errore, fai mostrare al programma il suo stato:

```python
def apply_discount(price, percent):
    discount = price * percent / 100
    print(f"debug: price={price} percent={percent} discount={discount}")
    return price - discount

print(apply_discount(80, 25))
print(apply_discount(80, 0.25))
```

La riga di debug mostra subito che la seconda chiamata ha passato `0.25` intendendo «25%»: la funzione e chi la chiama intendono l'input in modo diverso. Togli le print di debug una volta corretto il bug.

## Dividi et impera

Quando non sai *dove* sia un bug, dimezza lo spazio di ricerca: controlla lo stato a metà del programma. Se è già sbagliato, il bug è nella prima metà; altrimenti nella seconda. Ripeti. Dieci controlli restringono mille righe.

> [!TIP] Il debug della paperella di gomma
> Spiega il codice riga per riga, ad alta voce, a qualcuno — o a una paperella di gomma. Dire cosa *dovrebbe* fare ogni riga spesso rivela quella che non lo fa.

## Prima riproduci

Un bug che non riesci a riprodurre non puoi nemmeno verificare di averlo corretto. Trova l'input più piccolo che lo scatena e tienilo: diventa un caso di test. In Dev Playground ogni test degli esercizi è esattamente questo: un input riproducibile con un output atteso.

```quiz id=fun-dbg-q1 type=single skill=fun-debugging
? Un programma stampa il totale sbagliato ma nessun errore. Che tipo di errore è?
- Errore di sintassi
- Errore di runtime
+ Errore logico
> Il programma arriva fino in fondo: semplicemente calcola la cosa sbagliata.
```

```quiz id=fun-dbg-q2 type=single skill=fun-debugging
? Hai uno script di 400 righe con il risultato finale sbagliato. Qual è il primo passo più efficiente?
- Riscrivere tutto lo script
- Aggiungere una print dopo ogni riga
+ Controllare lo stato verso metà per capire quale metà contiene il bug
- Cambiare operatori finché il risultato sembra giusto
> La bisezione trova la zona difettosa in pochi controlli; le modifiche a caso creano nuovi bug.
```

```quiz id=fun-dbg-q3 type=predict skill=fun-debugging
? Dovrebbe contare i numeri maggiori di 10, ma ha un errore logico. Che cosa stampa davvero?
~~~
values = [5, 12, 10, 30]
count = 0
for v in values:
    if v >= 10:
        count = count + 1
print(count)
~~~
= 3
> `>=` conta anche il 10, dando 3 invece dei 2 voluti: un classico bug sul limite.
```

```exercise
fun-ex-debug-total
```

> [!SUMMARY]
> - Gli errori di sintassi impediscono l'avvio, quelli di runtime fermano l'esecuzione, quelli logici producono in silenzio risultati sbagliati.
> - Leggi tutto il messaggio di errore: di solito contiene la soluzione.
> - Traccia lo stato con print, dimezza il programma, riproduci prima di correggere.
