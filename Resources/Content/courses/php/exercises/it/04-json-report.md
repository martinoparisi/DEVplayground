---
id: php-ex-json-report
title: Da JSON a HTML sicuro
---
## Description
Scrivi `function renderReviews(string $json): string`. Il JSON è una lista di oggetti `{"user": string, "stars": int, "text": string}`. Restituisci una lista HTML:

```html
<ul>
<li><b>Ada</b> ★★★★☆ Great &amp; fast</li>
</ul>
```

- Fai l'escape di `user` e `text` con `htmlspecialchars(..., ENT_QUOTES)`.
- Stelle: tante `★` quanto vale `stars` (limitato a 0–5), poi `☆` fino a 5.
- Un JSON non valido restituisce `<p>Invalid data</p>`.

Ogni parte sta su una riga a sé, con un a capo finale dopo `</ul>`.

## Objective
Decodificare JSON in sicurezza e fare l'escape del testo non fidato.

## Explanation
`JSON_THROW_ON_ERROR` trasforma l'input non valido in un'eccezione che catturiamo. Ogni pezzo di testo dell'utente passa da `htmlspecialchars`, quindi il markup in una recensione viene mostrato, non eseguito.

## Hints
1. `json_decode($json, true, flags: JSON_THROW_ON_ERROR)` dentro `try`/`catch (JsonException)`.
2. Limita con `max(0, min(5, $stars))` e costruisci le stelle con `str_repeat`.
3. Fai l'escape sia di `user` sia di `text`.

## Test names
- Output con escape
- JSON non valido
