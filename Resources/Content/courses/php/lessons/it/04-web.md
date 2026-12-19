## Come PHP serve il web

In produzione, un server web (nginx o Apache con PHP-FPM) esegue uno script PHP per ogni richiesta HTTP. Lo script legge la richiesta dalle superglobali — `$_GET`, `$_POST`, `$_SERVER` — e tutto ciò che stampa con echo diventa il corpo della risposta. Qui il codice gira come script da riga di comando, quindi ci concentriamo sulle parti che scrivi tu: costruire HTML in sicurezza e produrre JSON per le API.

## Fare l'escape dell'output

Qualsiasi testo che arriva dagli utenti va **sottoposto a escape** prima di essere messo nell'HTML. Altrimenti un nome come `<script>…</script>` verrebbe eseguito nei browser degli altri — un attacco di cross-site scripting (XSS).

```php
<?php
function e(string $text): string
{
    return htmlspecialchars($text, ENT_QUOTES | ENT_HTML5, 'UTF-8');
}

$comments = [
    ["author" => "Ada", "text" => "Great post!"],
    ["author" => "<script>alert('x')</script>", "text" => "Tom & Jerry say \"hi\""],
];

echo "<ul>\n";
foreach ($comments as $c) {
    echo "  <li><strong>" . e($c["author"]) . "</strong>: " . e($c["text"]) . "</li>\n";
}
echo "</ul>\n";
```

> [!WARNING] Fai l'escape al momento dell'output
> Memorizza i dati così come li ha scritti l'utente e fai l'escape quando li stampi, usando la funzione giusta per il contesto: `htmlspecialchars` per l'HTML, `json_encode` per il JSON, le prepared statement per il SQL.

## JSON per le API

`json_encode` trasforma array e oggetti in JSON; `json_decode($text, true)` analizza il JSON in array associativi. Usa `JSON_THROW_ON_ERROR` così un JSON non valido solleva un'eccezione invece di restituire `null` in silenzio.

```php
<?php
$payload = '{"items": [{"sku": "A1", "qty": 2, "price": 9.5}, {"sku": "B7", "qty": 1, "price": 20}]}';

try {
    $order = json_decode($payload, true, flags: JSON_THROW_ON_ERROR);
} catch (JsonException $e) {
    exit("Invalid JSON: " . $e->getMessage() . "\n");
}

$total = 0;
foreach ($order["items"] as $item) {
    $total += $item["qty"] * $item["price"];
}

echo json_encode(["items" => count($order["items"]), "total" => $total, "currency" => "EUR"],
                 JSON_PRETTY_PRINT | JSON_THROW_ON_ERROR), "\n";
```

```quiz id=php-web-q1 type=predict skill=php-web lang=php
? Che cosa stampa?
~~~
<?php
echo htmlspecialchars('<b>"Tom" & Jerry</b>', ENT_QUOTES), "\n";
~~~
= &lt;b&gt;&quot;Tom&quot; &amp; Jerry&lt;/b&gt;
> Ogni carattere speciale diventa un'entità HTML, così il browser mostra il testo invece di interpretarlo.
```

```quiz id=php-web-q2 type=single skill=php-web
? Dove va fatto l'escape per l'HTML del testo fornito dagli utenti?
+ Quando viene scritto nella risposta HTML
- Quando viene salvato nel database
- Mai: i browser lo fanno automaticamente
> L'escape dipende dal contesto dell'output, quindi fallo al momento dell'output.
```

```exercise
php-ex-json-report
```

> [!SUMMARY]
> - PHP viene eseguito a ogni richiesta; l'output stampato diventa la risposta HTTP.
> - Fai l'escape del testo non fidato con `htmlspecialchars` prima di metterlo nell'HTML.
> - Usa `json_encode`/`json_decode` con `JSON_THROW_ON_ERROR` per le API.
