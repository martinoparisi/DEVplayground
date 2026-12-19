---
id: js-ex-scores
title: Report di classe con i metodi degli array
---
## Description
Dato un array di oggetti `{ name, score }`, scrivi `report(students)` che restituisca un oggetto con:

- `passed`: i nomi degli studenti con punteggio **da 60 in su**, in ordine alfabetico;
- `average`: il punteggio medio arrotondato a **un decimale** (come numero), oppure `0` per un array vuoto;
- `best`: il nome dello studente con il punteggio più alto (il primo in caso di parità), oppure `null` se vuoto.

Usa i metodi degli array (`filter`, `map`, `reduce`, `sort`) invece dei cicli `for`.

## Objective
Combinare i metodi degli array per rispondere a domande sui dati.

## Explanation
`filter` + `map` + `sort` costruisce la lista dei nomi. `reduce` somma i punteggi, e un secondo `reduce` tiene il migliore finora (usare `>` mantiene il primo in caso di parità). `Math.round(x * 10) / 10` arrotonda a un decimale restando un numero.

## Hints
1. `students.filter(s => s.score >= 60).map(s => s.name)` dà i nomi; le stringhe si ordinano alfabeticamente con `.sort()`.
2. Somma con `reduce((sum, s) => sum + s.score, 0)`; arrotonda con `Math.round(x * 10) / 10`.
3. Per il migliore, `reduce` senza valore iniziale tenendo `s.score > top.score ? s : top`. Gestisci prima l'array vuoto.

## Test names
- Classe tipica
- Arrotondamento e parità
- Vuoto
- Un decimale
