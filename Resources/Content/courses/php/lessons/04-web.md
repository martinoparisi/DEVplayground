## How PHP serves the web

In production, a web server (nginx or Apache with PHP-FPM) runs a PHP script for every HTTP request. The script reads the request from superglobals — `$_GET`, `$_POST`, `$_SERVER` — and whatever it echoes becomes the response body. Here the code runs as a command-line script, so we focus on the parts you write yourself: building HTML safely and producing JSON for APIs.

## Escaping output

Any text that comes from users must be **escaped** before it is placed into HTML. Otherwise a name like `<script>…</script>` would run in other people's browsers — a cross-site scripting (XSS) attack.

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

> [!WARNING] Escape at output time
> Store data as the user typed it and escape when you print it, using the right function for the context: `htmlspecialchars` for HTML, `json_encode` for JSON, prepared statements for SQL.

## JSON for APIs

`json_encode` turns arrays and objects into JSON; `json_decode($text, true)` parses JSON into associative arrays. Use `JSON_THROW_ON_ERROR` so invalid JSON raises an exception instead of returning `null` quietly.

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
? What does this print?
~~~
<?php
echo htmlspecialchars('<b>"Tom" & Jerry</b>', ENT_QUOTES), "\n";
~~~
= &lt;b&gt;&quot;Tom&quot; &amp; Jerry&lt;/b&gt;
> Each special character becomes an HTML entity, so the browser shows the text instead of interpreting it.
```

```quiz id=php-web-q2 type=single skill=php-web
? Where should user-provided text be escaped for HTML?
+ When it is written into the HTML response
- When it is saved to the database
- Never: browsers escape it automatically
> Escaping depends on the output context, so do it at output time.
```

```exercise
php-ex-json-report
```

> [!SUMMARY]
> - PHP runs per request; echoed output becomes the HTTP response.
> - Escape untrusted text with `htmlspecialchars` before putting it in HTML.
> - Use `json_encode`/`json_decode` with `JSON_THROW_ON_ERROR` for APIs.
