## Lists

HTML has three kinds of lists:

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

- `<ul>` — unordered list; `<ol>` — ordered list. Both contain only `<li>` items.
- `<dl>` — description list of `<dt>` (term) and `<dd>` (description) pairs.

Lists can be nested by putting a new `<ul>`/`<ol>` **inside** an `<li>`. Navigation menus are typically lists of links, because they *are* lists.

```quiz id=html-list-q1 type=single skill=html-data
? Which element fits installation steps that must be followed in order?
- `<ul>`
+ `<ol>`
- `<dl>`
- A series of `<p>` with numbers typed in
> `<ol>` numbers items automatically and tells assistive technology the order is meaningful.
```

## Tables are for tabular data

Use tables for data with rows and columns — timetables, price lists, results — never for page layout (that's CSS Grid's job).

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

| Element | Role |
|---------|------|
| `<caption>` | Title of the table, announced by screen readers |
| `<thead>`, `<tbody>`, `<tfoot>` | Group header, body and footer rows |
| `<tr>` | A row |
| `<th scope="col">` | Header for a column |
| `<th scope="row">` | Header for a row |
| `<td>` | A data cell |

Proper `<th>` cells let a screen reader announce "SQL, Completed: 0" instead of a meaningless "0". `colspan` and `rowspan` let cells span several columns or rows.

> [!MISTAKE] Bold `<td>` instead of `<th>`
> Making the first row bold with CSS looks like a header but isn't one. Use `<th>` and style it if needed.

```quiz id=html-list-q2 type=single skill=html-data
? What does `scope="row"` on a `<th>` mean?
+ The cell is the header for the cells in its row
- The cell spans the entire row
- The row is highlighted
> `scope` tells assistive technology which cells a header describes.
```

```quiz id=html-list-q3 type=truefalse skill=html-data
? Tables are the recommended way to create a two-column page layout.
= false
> Layout tables confuse screen readers and are hard to make responsive. Use CSS Flexbox or Grid.
```

```exercise
html-ex-timetable
```

> [!SUMMARY]
> - `<ul>` for unordered, `<ol>` for ordered, `<dl>` for term/description pairs.
> - Tables are for data: add `<caption>`, group rows, use `<th scope>` for headers.
> - Never use tables for layout.
