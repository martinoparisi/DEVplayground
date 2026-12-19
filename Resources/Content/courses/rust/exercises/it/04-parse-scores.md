---
id: rust-ex-parse-scores
title: Leggere i punteggi con Result
---
## Description
Scrivi `fn total(input: &str) -> Result<u32, String>` che sommi punteggi separati da virgole come `"10, 20,5"`.

- Ogni punteggio deve essere un numero intero da 0 a 100.
- Un valore che non è un numero restituisce `Err(format!("not a number: {value}"))` (valore senza spazi).
- Un numero sopra 100 restituisce `Err(format!("out of range: {n}"))`.
- Un input vuoto (o fatto solo di spazi) restituisce `Ok(0)`.

## Objective
Usare `Result`, `?` e `map_err` per segnalare il primo problema.

## Explanation
`map_err` converte l'errore di analisi nel nostro errore `String`, e `?` lo restituisce subito. I controlli sull'intervallo restituiscono `Err` in modo esplicito. Niente `unwrap` significa niente panic, qualunque sia l'input.

## Hints
1. Gestisci prima il caso vuoto con `input.trim().is_empty()`.
2. `value.parse::<u32>().map_err(|_| format!(...))?` ti dà il numero o restituisce l'errore.
3. Controlla `n > 100` prima di sommare.

## Test names
- Input valido
- Errori
