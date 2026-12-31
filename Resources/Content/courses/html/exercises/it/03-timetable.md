---
id: html-ex-timetable
title: Un orario accessibile
---
## Description
Trasforma l'orario di studio in una tabella accessibile:

- una `<caption>` con il testo **Weekly study plan**;
- una riga in `<thead>` con tre intestazioni di colonna (`<th scope="col">`): Day, Topic, Minutes;
- un `<tbody>` con una riga per giorno, dove il **giorno** è un'intestazione di riga (`<th scope="row">`) e argomento e minuti sono celle `<td>`.

Dati: Monday — HTML — 30, Tuesday — CSS — 45, Wednesday — JavaScript — 40.

## Objective
Strutturare dati tabellari con intestazioni e didascalia.

## Explanation
Le intestazioni di colonna in `<thead>` e quelle di riga con `scope="row"` permettono ai lettori di schermo di annunciare ogni cella con le sue intestazioni, per esempio «Tuesday, Minutes, 45».

## Hints
1. Struttura: `table > caption + thead + tbody`, le righe sono `<tr>`.
2. Intestazioni di colonna: `<th scope="col">`; la prima cella di ogni riga del corpo: `<th scope="row">`.
3. Le altre celle sono `<td>`.

## Test names
- Didascalia
- Tre intestazioni di colonna
- Intestazioni di riga per i giorni
- Celle di dati
