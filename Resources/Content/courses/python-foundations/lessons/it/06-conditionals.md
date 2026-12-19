## Scegliere cosa eseguire

Finora ogni riga veniva eseguita ogni volta. I programmi veri reagiscono: rifiutano una password sbagliata, applicano uno sconto solo ai soci, stampano «gelo» solo quando fa freddo. L'istruzione `if` esegue un blocco di codice solo quando una condizione è vera:

```python
temperature = -3

if temperature < 0:
    print("Freezing! Watch out for ice.")
    print("Wear gloves.")

print("Have a nice day.")
```

I due punti `:` chiudono la riga della condizione, e le righe **indentate** sotto formano il blocco che appartiene all'`if`. Python usa l'indentazione — per convenzione 4 spazi — per sapere dove inizia e finisce un blocco. L'ultima `print` non è indentata, quindi viene sempre eseguita.

> [!MISTAKE] Indentazione incoerente
> Ogni riga di un blocco deve avere la stessa indentazione. Mescolare 2 e 4 spazi, o dimenticare di indentare dopo i due punti, provoca un `IndentationError`.

## else ed elif

`else` offre un'alternativa quando la condizione è falsa. `elif` («altrimenti se») aggiunge altre condizioni, controllate in ordine:

```python
score = 74

if score >= 90:
    grade = "A"
elif score >= 75:
    grade = "B"
elif score >= 60:
    grade = "C"
else:
    grade = "F"

print(grade)
```

Python controlla le condizioni **dall'alto in basso** ed esegue solo il **primo** blocco con condizione vera; gli altri vengono saltati. Per questo l'ordine conta: se `score >= 60` venisse per primo, un punteggio di 95 prenderebbe una C.

```quiz id=py-if-q1 type=predict skill=py-control
? Che cosa stampa?
~~~
x = 15
if x > 10:
    print("big")
elif x > 5:
    print("medium")
if x % 2 == 1:
    print("odd")
else:
    print("even")
~~~
= big
= odd
> La prima catena `if`/`elif` esegue solo il suo primo ramo vero («big»). Il secondo `if` è un'istruzione separata, valutata in modo indipendente.
```

## Condizioni annidate

I blocchi possono contenere altre istruzioni `if`. Annidare è utile ma gli annidamenti profondi diventano difficili da leggere; combinare le condizioni con `and`/`or` spesso li appiattisce.

```python
age = 16
with_parent = True

if age >= 18:
    print("Admitted")
else:
    if with_parent:
        print("Admitted with a parent")
    else:
        print("Not admitted")

# Equivalent, flatter:
if age >= 18 or with_parent:
    print("Admitted (one way or another)")
```

## Veridicità

Un `if` non ha bisogno per forza di un booleano. Python considera alcuni valori **falsi**: `False`, `0`, `0.0`, `""` (stringa vuota), `None` e le collezioni vuote come `[]` e `{}`. Tutto il resto è **vero**.

```python
name = ""
if name:
    print("Hello", name)
else:
    print("Name is empty")
```

Usa la veridicità per i controlli del tipo «c'è qualcosa?». Per i numeri, un confronto esplicito (`if count > 0:`) di solito è più chiaro di `if count:`.

```quiz id=py-if-q2 type=multiple skill=py-control
? Quali valori sono falsi? Seleziona tutte le risposte corrette.
+ `0`
+ `""`
- `"0"`
- `[0]`
+ `None`
> `"0"` è una stringa non vuota e `[0]` una lista non vuota, quindi sono entrambi veri.
```

## Espressioni condizionali

Per scegliere semplicemente tra due valori c'è una forma su una riga: `valore_se_vero if condizione else valore_se_falso`.

```python
stock = 0
label = "In stock" if stock > 0 else "Sold out"
print(label)
```

```quiz id=py-if-q3 type=single skill=py-control
? Con `n = 0`, quale ramo viene eseguito?
~~~
if n > 0:
    print("positive")
elif n < 0:
    print("negative")
~~~
- "positive"
- "negative"
+ Nessuno: non viene stampato nulla
> Nessuna condizione è vera e non c'è un `else`, quindi non viene eseguito nessun blocco. Se devi gestire lo zero, aggiungi un `else` o una terza condizione.
```

> [!PRACTICE] Dove compaiono le condizioni
> Validazione dell'input («l'età è tra 0 e 130?»), feature flag, regole di prezzo, logica dei giochi e controllo degli accessi sono tutte catene di condizioni. Tieni ogni condizione semplice, metti prima i casi più specifici e chiudi con un `else` che gestisce esplicitamente «tutto il resto».

```exercise
py-ex-leap-year
```

> [!SUMMARY]
> - `if condizione:` seguito da un blocco indentato esegue il blocco solo quando la condizione è vera.
> - In una catena `if`/`elif`/`else` viene eseguito solo il primo ramo vero: ordina le condizioni con cura.
> - Valori falsi: `False`, `0`, `""`, `None`, collezioni vuote.
> - `a if condizione else b` sceglie tra due valori in un'unica espressione.
