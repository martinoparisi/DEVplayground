## Raccogliere input

I form permettono agli utenti di inserire dati: iscrizioni, ricerche, impostazioni. Un `<form>` raggruppa i controlli e invia i loro valori da qualche parte quando viene inviato.

```html
<form action="/subscribe" method="post">
  <label for="email">Email</label>
  <input id="email" name="email" type="email" required autocomplete="email">

  <label for="plan">Plan</label>
  <select id="plan" name="plan">
    <option value="free">Free</option>
    <option value="pro">Pro</option>
  </select>

  <button type="submit">Subscribe</button>
</form>
```

- `name` è la chiave con cui viene inviato il valore.
- `action` è dove vanno i dati; `method` di solito è `get` (ricerche, visibile nell'URL) o `post` (modifiche, dati privati).
- Un `<button>` dentro un form lo invia per default.

## Le etichette non sono facoltative

Ogni controllo ha bisogno di un'**etichetta**. Cliccare l'etichetta mette a fuoco il campo (un bersaglio più grande), e i lettori di schermo la annunciano. Collegale con `for`/`id`, oppure racchiudi il controllo:

```html
<label for="name">Full name</label>
<input id="name" name="name">

<label><input type="checkbox" name="terms" required> I accept the terms</label>
```

> [!MISTAKE] Placeholder come etichetta
> Il testo `placeholder` sparisce quando si inizia a scrivere e spesso ha poco contrasto. Usalo per gli esempi («e.g. ada@example.com»), mai al posto di una `<label>`.

## I tipi di input aiutano gli utenti

Il `type` giusto dà la tastiera corretta sul telefono, un selettore di date e una validazione integrata:

| Tipo | Uso |
|------|-----|
| `email` | Indirizzi email — valida il formato |
| `password` | Caratteri nascosti |
| `number` | Numeri, con `min`, `max`, `step` |
| `tel` | Numeri di telefono (tastierino numerico) |
| `date`, `time` | Selettori nativi |
| `checkbox` | Opzioni sì/no indipendenti |
| `radio` | Una scelta in un gruppo (stesso `name`) |
| `search`, `url`, `color`, `range` | Input specializzati |

```html
<form>
  <fieldset>
    <legend>Experience</legend>
    <label><input type="radio" name="level" value="new" checked> New to coding</label>
    <label><input type="radio" name="level" value="some"> Some experience</label>
  </fieldset>
  <label for="age">Age</label>
  <input id="age" name="age" type="number" min="10" max="120">
  <label for="bio">Short bio</label>
  <textarea id="bio" name="bio" rows="3" maxlength="200"></textarea>
  <button>Save</button>
</form>
```

`<fieldset>` e `<legend>` raggruppano controlli collegati — indispensabili per i gruppi di radio, così la domanda viene annunciata con ogni opzione.

## Validazione integrata

Attributi come `required`, `minlength`, `maxlength`, `min`, `max` e `pattern` fanno bloccare l'invio dal browser e spiegano il problema. Prova a inviare questo form vuoto:

```html
<form>
  <label for="user">Username (3–12 letters)</label>
  <input id="user" name="user" required pattern="[A-Za-z]{3,12}">
  <button>Create</button>
</form>
```

> [!WARNING] Valida anche sul server
> La validazione del browser aiuta gli utenti, ma chiunque può aggirarla. Un server deve sempre validare e ripulire i dati che riceve.

```quiz id=html-form-q1 type=single skill=html-forms
? Perché dare lo stesso `name` a due pulsanti radio?
+ Così selezionarne uno deseleziona l'altro: formano un unico gruppo
- Così vengono inviati entrambi al server
- È obbligatorio per lo stile
> I radio con lo stesso nome si escludono a vicenda.
```

```quiz id=html-form-q2 type=multiple skill=html-forms
? Che cosa offre una `<label>` collegata correttamente? Seleziona tutte le risposte corrette.
+ Un bersaglio di clic più grande che mette a fuoco l'input
+ Un nome per il campo annunciato dai lettori di schermo
- La validazione lato server
> Le etichette riguardano usabilità e accessibilità; la validazione è un'altra questione.
```

```quiz id=html-form-q3 type=fill skill=html-forms
? Quale `type` di input valida gli indirizzi email e mostra la tastiera email sui telefoni? `<input type="_____">`
= email
> `type="email"`.
```

```exercise
html-ex-signup-form
```

> [!SUMMARY]
> - I form raggruppano controlli; `name` identifica ogni valore; i pulsanti inviano.
> - Ogni controllo ha bisogno di una `<label>`; raggruppa i radio con `<fieldset>`/`<legend>`.
> - Scegli tipi di input specifici e attributi di validazione — e valida sempre anche sul server.
