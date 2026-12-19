---
id: go-proj-shortener-1
title: "Accorciatore di URL 1/3: lo store"
---
## Description
Scrivi il cuore del servizio, ancora senza HTTP. I test aggiungono il proprio `main`.

- `Encode(n int) string` scrive `n` in base 62 con l'`alphabet` dato: `Encode(0)` è `"0"`, `Encode(62)` è `"10"`, `Encode(1000)` è `"g8"`.
- `Store` tiene i link per codice e il codice di ogni URL. I codici sono `Encode(1000)`, `Encode(1001)`, … in ordine di creazione.
- `Shorten(url)` accetta solo URL che iniziano con `http://` o `https://` **e** hanno qualcosa dopo; altrimenti restituisce un errore che avvolge `ErrInvalidURL`. Accorciare due volte lo stesso URL restituisce lo stesso codice.
- `Resolve(code)` restituisce l'URL e conta una visita nei `Visits` del link; un codice sconosciuto restituisce `ErrNotFound`.

## Objective
Modellare il dominio con struct, map ed errori sentinella.

## Explanation
Due map danno ricerche O(1) in entrambe le direzioni. `fmt.Errorf("%w: …", ErrInvalidURL, …)` aggiunge dettagli mantenendo la sentinella, così chi chiama la verifica con `errors.Is` invece di confrontare i messaggi. I link sono memorizzati come puntatori così `Resolve` può aggiornare `Visits` sul posto.

## Hints
1. Base 62: prendi ripetutamente `n % 62` come cifra successiva (da destra) e dividi per 62.
2. Campi dello store: `links map[string]*Link`, `byURL map[string]string`, `next int` (parte da 1000) — le map vanno create in `NewStore`.
3. `strings.HasPrefix(url, "https://") && len(url) > len("https://")`.

## Test names
- Base 62
- Accorciare e risolvere
- Errori tipizzati
