## Che cos'è un programma

Un programma è un elenco di istruzioni che il computer esegue **esattamente** e **nell'ordine dato**. Il computer non indovina cosa intendevi: se un'istruzione è ambigua o scritta male, si ferma e te lo dice.

I programmi Python sono semplici file di testo che terminano con `.py`. Quando ne esegui uno, un programma chiamato **interprete Python** legge il file, controlla che ogni riga rispetti la grammatica di Python, lo traduce in una forma interna chiamata *bytecode* ed esegue le istruzioni dall'alto verso il basso.

Ecco un programma Python completo. Premi **Provalo** per eseguirlo, poi cambia il testo ed eseguilo di nuovo.

```python
print("Hello, world!")
print("I am learning Python.")
```

`print` è una **funzione** predefinita: un comportamento con un nome che puoi usare. Le parentesi la chiamano, e ciò che metti al loro interno — qui un pezzo di testo — è ciò che riceve. Il testo tra virgolette si chiama **stringa**.

> [!NOTE] Dove va l'output?
> `print` scrive sullo *standard output* (stdout). In un terminale è lo schermo; in Dev Playground è la console sotto l'editor. Gli errori vanno su un canale separato, lo *standard error*, mostrato in rosso.

## Le istruzioni vengono eseguite in ordine

Ogni riga qui sopra è un'**istruzione**. Python le esegue una dopo l'altra, quindi l'ordine delle righe è l'ordine dell'output. Questa idea — la *sequenza* — è il primo dei tre mattoni di ogni programma. Gli altri due, la *selezione* (scegliere) e la *ripetizione* (i cicli), arrivano nelle prossime lezioni.

```python
print("1. Boil water")
print("2. Add pasta")
print("3. Wait 9 minutes")
```

## Commenti

Una riga che inizia con `#` è un **commento**. Python la ignora completamente: esiste per le persone. I buoni commenti spiegano *perché* si fa qualcosa, non *cosa* fa il codice in modo evidente.

```python
# Prices include VAT because the shop shows them that way.
print("Total: 12.20")
```

## Stampare numeri e calcoli

`print` non si limita al testo. I numeri si scrivono senza virgolette, e Python esegue i calcoli prima di stampare:

```python
print(7 + 5)
print("7 + 5")
print(2 * 60 * 60, "seconds in two hours")
```

La prima riga stampa `12` perché `7 + 5` è un calcolo. La seconda stampa i caratteri `7 + 5` perché le virgolette ne fanno una stringa. Nella terza riga `print` riceve due valori separati da una virgola e li stampa con uno spazio in mezzo.

```quiz id=py-intro-q1 type=predict skill=py-basics
? Che cosa stampa questo programma?
~~~
print("3 * 4")
print(3 * 4)
~~~
= 3 * 4
= 12
> Il primo argomento è una stringa, stampata così com'è. Il secondo è un'espressione, quindi Python prima calcola 12.
```

## Quando Python non ti capisce

Se una riga viola la grammatica di Python, il programma non viene eseguito **per niente** — nemmeno le righe precedenti. È un `SyntaxError`. Esegui questo esempio e leggi il messaggio:

```python error
print("Hello)
print("This line never runs")
```

Il messaggio indica la riga e più o meno la posizione del problema: la stringa che inizia con `"Hello` non finisce mai, perché manca la virgoletta di chiusura. Correggi aggiungendo `"` prima della `)`.

Gli errori che avvengono *durante* l'esecuzione sono diversi: le righe prima dell'errore vengono eseguite.

```python error
print("Step 1 done")
prnt("Step 2")
```

Qui viene stampato `Step 1 done`, poi Python arriva a `prnt`, che non è un nome che conosce, e si ferma con un `NameError`.

> [!MISTAKE] Errori di battitura nei nomi
> `Print`, `prnt` e `print` sono tre nomi diversi. Python **distingue maiuscole e minuscole** e non corregge da solo. Quando vedi `NameError: name '…' is not defined`, confronta l'ortografia carattere per carattere.

```quiz id=py-intro-q2 type=single skill=py-basics
? Un file contiene una `print` valida alla riga 1 e una parentesi di chiusura mancante alla riga 2. Che cosa succede quando lo esegui?
- La riga 1 stampa, poi Python segnala un errore alla riga 2
+ Non viene stampato nulla: Python segnala un SyntaxError prima di eseguire qualsiasi cosa
- Python salta la riga 2 ed esegue il resto
- Python aggiunge la parentesi da solo
> Python controlla la grammatica dell'intero file prima di eseguirlo. Un SyntaxError in qualsiasi punto impedisce al programma di partire.
```

## In pratica

Ogni strumento Python che costruirai — uno script che rinomina foto, un web server, un'analisi di dati — è comunque una sequenza di istruzioni eseguite dall'interprete. Prendere confidenza con *eseguire*, *leggere l'output* e *leggere gli errori* è l'abitudine più preziosa che puoi costruire nella prima ora.

```exercise
py-ex-hello
```

```quiz id=py-intro-q3 type=truefalse skill=py-basics
? I commenti (righe che iniziano con `#`) cambiano il comportamento di un programma.
= false
> L'interprete ignora completamente i commenti. Sono note per chi legge il codice.
```

> [!SUMMARY]
> - Un programma Python è un file di testo con istruzioni eseguite **dall'alto in basso** dall'interprete.
> - `print(...)` scrive valori sullo standard output; il testo va tra virgolette, i calcoli no.
> - `#` inizia un commento.
> - Un `SyntaxError` impedisce l'esecuzione dell'intero file; gli altri errori fermano il programma alla riga che fallisce.
