---
id: astro-ex-frontmatter
title: Una piccola content collection
---
## Description
Scrivi `loadCollection(files)` dove `files` associa nomi di file a sorgenti Markdown. Per ogni file:

1. separa il frontmatter (tra le prime due righe `---`) dal corpo;
2. analizza le righe `chiave: valore`: `[a, b]` → array di stringhe, `true`/`false` → booleani, tutto il resto una stringa;
3. valida: `title` deve essere una stringa non vuota e `date` deve corrispondere a `YYYY-MM-DD`; altrimenti raccogli l'errore `"<file>: invalid title"` o `"<file>: invalid date"` (si controlla prima il titolo, un errore per file);
4. imposta come predefiniti `tags` a `[]` e `draft` a `false`.

Restituisci `{ entries, errors }` dove `entries` sono `{ id, data, body }` (id = nome del file senza `.md`), ordinate per data, dalla più recente.

## Objective
Analizzare e validare contenuti strutturati come un loader di collection.

## Explanation
Un'espressione regolare separa il blocco del frontmatter dal corpo. Ogni riga diventa un valore tipizzato; i valori predefiniti vengono uniti *prima* dei dati analizzati così vincono i valori espliciti. I file non validi vengono segnalati invece di far andare in crash l'intera collection.

## Hints
1. Usa `/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/` per ottenere le due parti.
2. Converti le liste `[a, b]` e i booleani; tieni il resto come stringhe.
3. Valida, applica i predefiniti con `{ tags: [], draft: false, ...data }`, poi ordina.

## Test names
- File validi e non validi
