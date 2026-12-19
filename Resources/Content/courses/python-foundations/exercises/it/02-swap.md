---
id: py-ex-swap
title: Scambia due valori
---
## Description
Il programma legge due righe e dovrebbe stamparle in **ordine inverso**. Al momento stampa due volte la seconda riga. Trova il bug e correggilo.

## Objective
Capire che l'assegnazione lega di nuovo un nome e che il vecchio valore va perso.

## Explanation
Dopo `left = right`, entrambi i nomi si riferiscono al secondo valore, quindi il primo è perso prima che venga eseguita `right = left`. L'assegnazione con le tuple valuta prima tutto il lato destro, poi lega di nuovo entrambi i nomi insieme.

## Hints
1. Traccia il programma con l'input `first` / `second`: a cosa si riferisce `left` dopo la prima assegnazione?
2. Devi conservare da qualche parte il valore originale di `left` prima di sovrascriverlo — oppure scambiare entrambi nello stesso momento.
3. Python può assegnare due nomi insieme: `a, b = b, a`.

## Test names
- Due parole
- Numeri come testo
