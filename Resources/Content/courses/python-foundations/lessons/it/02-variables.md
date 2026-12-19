## Dare un nome ai valori

I programmi devono ricordare le cose: il nome di un utente, un totale progressivo, il punteggio attuale. Una **variabile** è un nome che si riferisce a un valore. La crei con un'**assegnazione**:

```python
name = "Martino"
age = 19

print(name)
print(age)
```

Leggi `=` come «*è legato a*» o «*ora si riferisce a*», non come «uguale» in senso matematico. La riga `age = 19` significa: valuta il lato destro (`19`), poi fai riferire il nome `age` a quel valore.

> [!DEFINITION] Assegnazione
> `name = expression` valuta l'espressione a **destra**, poi lega il nome a **sinistra** al valore ottenuto. Se il nome esisteva già, ora si riferisce al nuovo valore.

## Riassegnazione

Una variabile può essere legata a un nuovo valore in qualsiasi momento. Il vecchio valore non è più «dentro» la variabile:

```python
score = 10
print(score)
score = 25
print(score)
```

Poiché il lato destro viene valutato per primo, una variabile può comparire su entrambi i lati. È così che aggiorni un valore partendo da quello attuale:

```python
lives = 3
lives = lives - 1
print(lives)
```

Python calcola `lives - 1` usando il valore *attuale* (`3`), ottiene `2` e lega di nuovo `lives` a `2`.

```quiz id=py-var-q1 type=predict skill=py-variables
? Traccia il programma e scrivi il suo output.
~~~
x = 5
y = x
x = x + 2
print(x, y)
~~~
= 7 5
> `y = x` lega `y` al valore 5. Riassegnare `x` dopo non cambia `y`: i numeri sono valori, non collegamenti tra variabili.
```

## Usare una variabile prima che esista

Le istruzioni vengono eseguite in ordine, quindi un nome va assegnato prima di essere letto:

```python error
print(total)
total = 100
```

Questo fallisce con `NameError: name 'total' is not defined`, perché alla riga 1 l'assegnazione della riga 2 non è ancora avvenuta.

## Regole e convenzioni per i nomi

I nomi possono contenere lettere, cifre e trattini bassi, e non possono iniziare con una cifra. Distinguono maiuscole e minuscole (`Age` e `age` sono diversi). Alcune parole sono riservate a Python e non si possono usare come nomi, come `if`, `for`, `class`, `def` e `True`.

| Nome | Valido? | Perché |
|------|--------|-----|
| `user_name` | Sì | Lettere e trattino basso |
| `total2` | Sì | Cifre ammesse dopo il primo carattere |
| `2nd_place` | No | Inizia con una cifra |
| `first-name` | No | `-` è l'operatore meno |
| `class` | No | Parola chiave riservata |

Per convenzione (PEP 8) le variabili Python usano lo **snake_case**: parole minuscole unite da trattini bassi, come `max_speed` o `items_in_cart`. Scegli nomi che dicano cosa *significa* il valore: `seconds_left` è molto più chiaro di `s` o `x2`.

> [!TIP] Nomi per chi legge
> Leggerai il tuo codice molto più spesso di quanto lo scrivi. Un buon nome rende inutile un commento.

## Assegnare più nomi insieme

Python ti permette di assegnare più nomi in una riga. È anche un modo pulito per **scambiare** due valori senza una variabile temporanea:

```python
width, height = 1920, 1080
print(width, height)

a, b = "left", "right"
a, b = b, a
print(a, b)
```

Il lato destro `b, a` viene valutato completamente per primo (producendo `"right", "left"`), e solo dopo i nomi a sinistra vengono legati di nuovo.

```quiz id=py-var-q2 type=single skill=py-variables
? Quale nome segue le convenzioni di Python per una variabile con il numero di messaggi non letti?
- `UnreadMessages`
+ `unread_messages`
- `unread-messages`
- `um`
> Le variabili usano lo snake_case. Il `-` non è ammesso nei nomi, le ParoleConMaiuscole per convenzione sono riservate ai nomi delle classi, e `um` nasconde il significato.
```

> [!MISTAKE] Scambiare con due assegnazioni separate
> `a = b` seguito da `b = a` **non** scambia: dopo la prima riga entrambi i nomi si riferiscono al valore di `b`, quindi il valore originale di `a` è perso. Usa `a, b = b, a`.

```exercise
py-ex-swap
```

```quiz id=py-var-q3 type=predict skill=py-variables
? Che cosa stampa?
~~~
count = 1
count = count * 3
count = count + count
print(count)
~~~
= 6
> 1 × 3 = 3, poi 3 + 3 = 6. Ogni riga usa il valore prodotto dalla riga precedente.
```

> [!SUMMARY]
> - `name = value` lega un nome a un valore; il lato destro viene valutato per primo.
> - Riassegnare un nome lo fa riferire a un nuovo valore; gli altri nomi non cambiano.
> - Usa nomi descrittivi in snake_case; i nomi non possono iniziare con una cifra né essere parole chiave.
> - `a, b = b, a` scambia due valori.
