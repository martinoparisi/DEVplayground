---
id: py2-ex-transaction
title: Una transazione tutto-o-niente
---
## Description
Scrivi un context manager `transaction(items)` per una lista:

- dentro il blocco `with` il codice modifica liberamente `items`;
- se il blocco termina normalmente, le modifiche restano;
- se ne esce un'eccezione, `items` viene ripristinata **sul posto** (stesso oggetto lista) al contenuto che aveva prima del blocco, e viene sollevata una `TransactionError` con il messaggio `transaction failed: <messaggio originale>` e l'eccezione originale come causa (`raise … from …`).

## Objective
Scrivere un context manager con contextlib e concatenare eccezioni.

## Explanation
La copia presa prima di `yield` è il punto di ripristino. Un'eccezione sollevata nel blocco `with` ricompare allo `yield`, dove la clausola `except` ripristina la lista con un'assegnazione a slice — `items[:] = …` modifica la lista esistente, quindi ogni riferimento a essa vede il rollback — e solleva un errore di dominio che conserva l'originale come causa.

## Hints
1. Prendi `snapshot = list(items)` prima di `yield`.
2. Racchiudi lo `yield` in `try:` / `except Exception as err:`.
3. Ripristina con `items[:] = snapshot`, poi `raise TransactionError(f"transaction failed: {err}") from err`.

## Test names
- Commit e rollback
- Stesso oggetto lista
