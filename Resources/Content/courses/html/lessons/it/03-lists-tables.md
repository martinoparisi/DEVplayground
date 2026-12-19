## Liste

L'HTML ha tre tipi di liste:

```html
<h3>Shopping (order doesn't matter)</h3>
<ul>
  <li>Flour</li>
  <li>Eggs</li>
</ul>

<h3>Recipe steps (order matters)</h3>
<ol>
  <li>Mix flour and eggs</li>
  <li>Knead for ten minutes</li>
</ol>

<h3>Glossary (term and description pairs)</h3>
<dl>
  <dt>HTML</dt><dd>Structure of a page</dd>
  <dt>CSS</dt><dd>Presentation of a page</dd>
</dl>
```

- `<ul>` — lista non ordinata; `<ol>` — lista ordinata. Entrambe contengono solo elementi `<li>`.
- `<dl>` — lista di descrizioni con coppie `<dt>` (termine) e `<dd>` (descrizione).

Le liste si annidano mettendo una nuova `<ul>`/`<ol>` **dentro** un `<li>`. I menu di navigazione di solito sono liste di link, perché *sono* liste.

```quiz id=html-list-q1 type=single skill=html-data
? Quale elemento è adatto a passi di installazione da seguire in ordine?
- `<ul>`
+ `<ol>`
- `<dl>`
- Una serie di `<p>` con i numeri scritti a mano
> `<ol>` numera automaticamente gli elementi e dice alle tecnologie assistive che l'ordine ha un significato.
```

## Le tabelle sono per i dati tabellari

Usa le tabelle per dati con righe e colonne — orari, listini, risultati — mai per impaginare (è compito del CSS Grid).

```html
<table>
  <caption>Course progress</caption>
  <thead>
    <tr>
      <th scope="col">Course</th>
      <th scope="col">Lessons</th>
      <th scope="col">Completed</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th scope="row">Python</th>
      <td>16</td>
      <td>4</td>
    </tr>
    <tr>
      <th scope="row">SQL</th>
      <td>7</td>
      <td>0</td>
    </tr>
  </tbody>
</table>
```

| Elemento | Ruolo |
|---------|------|
| `<caption>` | Titolo della tabella, annunciato dai lettori di schermo |
| `<thead>`, `<tbody>`, `<tfoot>` | Raggruppano righe di intestazione, corpo e piè di tabella |
| `<tr>` | Una riga |
| `<th scope="col">` | Intestazione di una colonna |
| `<th scope="row">` | Intestazione di una riga |
| `<td>` | Una cella di dati |

Le celle `<th>` corrette permettono a un lettore di schermo di annunciare «SQL, Completed: 0» invece di uno «0» senza senso. `colspan` e `rowspan` fanno occupare a una cella più colonne o righe.

> [!MISTAKE] `<td>` in grassetto invece di `<th>`
> Mettere in grassetto la prima riga con il CSS la fa sembrare un'intestazione, ma non lo è. Usa `<th>` e dagli stile se serve.

```quiz id=html-list-q2 type=single skill=html-data
? Che cosa significa `scope="row"` su un `<th>`?
+ La cella è l'intestazione delle celle della sua riga
- La cella occupa l'intera riga
- La riga viene evidenziata
> `scope` dice alle tecnologie assistive quali celle descrive un'intestazione.
```

```quiz id=html-list-q3 type=truefalse skill=html-data
? Le tabelle sono il modo consigliato per creare un layout di pagina a due colonne.
= false
> Le tabelle di layout confondono i lettori di schermo e sono difficili da rendere responsive. Usa CSS Flexbox o Grid.
```

```exercise
html-ex-timetable
```

> [!SUMMARY]
> - `<ul>` per le liste non ordinate, `<ol>` per quelle ordinate, `<dl>` per coppie termine/descrizione.
> - Le tabelle sono per i dati: aggiungi `<caption>`, raggruppa le righe, usa `<th scope>` per le intestazioni.
> - Non usare mai le tabelle per impaginare.
