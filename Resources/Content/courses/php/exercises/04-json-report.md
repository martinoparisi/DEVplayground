---
id: php-ex-json-report
title: JSON to safe HTML
kind: write
difficulty: intermediate
runtime: php
lesson: php-web
skills: php-web
---
## Description
Write `function renderReviews(string $json): string`. The JSON is a list of objects `{"user": string, "stars": int, "text": string}`. Return an HTML list:

```html
<ul>
<li><b>Ada</b> ★★★★☆ Great &amp; fast</li>
</ul>
```

- Escape `user` and `text` with `htmlspecialchars(..., ENT_QUOTES)`.
- Stars: as many `★` as `stars` (clamped to 0–5), then `☆` up to 5.
- Invalid JSON returns `<p>Invalid data</p>`.

Each part is on its own line, with a trailing newline after `</ul>`.

## Objective
Decode JSON safely and escape untrusted text.

## Starter
```php
<?php
function renderReviews(string $json): string
{
    $reviews = json_decode($json, true);
    $html = "<ul>\n";
    foreach ($reviews as $r) {
        $html .= "<li><b>{$r['user']}</b> {$r['text']}</li>\n";
    }
    return $html . "</ul>\n";
}
```

## Solution
```php
<?php
function renderReviews(string $json): string
{
    try {
        $reviews = json_decode($json, true, flags: JSON_THROW_ON_ERROR);
    } catch (JsonException) {
        return "<p>Invalid data</p>\n";
    }
    $html = "<ul>\n";
    foreach ($reviews as $r) {
        $stars = max(0, min(5, (int) $r["stars"]));
        $html .= sprintf("<li><b>%s</b> %s%s %s</li>\n",
            htmlspecialchars($r["user"], ENT_QUOTES),
            str_repeat("★", $stars), str_repeat("☆", 5 - $stars),
            htmlspecialchars($r["text"], ENT_QUOTES));
    }
    return $html . "</ul>\n";
}
```

## Explanation
`JSON_THROW_ON_ERROR` turns bad input into an exception we catch. Every piece of user text goes through `htmlspecialchars`, so markup in a review is displayed, not executed.

## Hints
1. `json_decode($json, true, flags: JSON_THROW_ON_ERROR)` inside `try`/`catch (JsonException)`.
2. Clamp with `max(0, min(5, $stars))` and build stars with `str_repeat`.
3. Escape both `user` and `text`.

## Tests
```test name="Escaped output"
@@append
echo renderReviews('[{"user":"Ada","stars":4,"text":"Great & fast"},{"user":"<i>Bob</i>","stars":9,"text":"\"Wow\""}]');
@@expect
<ul>
<li><b>Ada</b> ★★★★☆ Great &amp; fast</li>
<li><b>&lt;i&gt;Bob&lt;/i&gt;</b> ★★★★★ &quot;Wow&quot;</li>
</ul>
```
```test name="Invalid JSON" hidden
@@append
echo renderReviews('{oops');
@@expect
<p>Invalid data</p>
```
