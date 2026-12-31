---
id: my-ex-leaderboard
title: Classifica con upsert
---
## Description
Il codice di partenza crea `scores(player PRIMARY KEY, best INT, games INT)`. Arrivano nuovi risultati: `ada 70`, `bob 95`, `cy 60`. Scrivi **un solo** upsert in modo che per ogni giocatore `games` aumenti di 1 e `best` mantenga il punteggio più alto tra il vecchio e il nuovo (i nuovi giocatori partono con `games = 1`).

Poi restituisci `player, best, games, position` dove `position` è il `RANK()` per `best` decrescente, ordinati per posizione e poi per giocatore.

## Objective
Combinare ON DUPLICATE KEY UPDATE con una funzione finestra.

## Explanation
L'alias di riga `new` contiene i valori in arrivo; `GREATEST` mantiene il punteggio migliore e `games` viene incrementato. La funzione finestra classifica senza comprimere le righe.

## Hints
1. Inserisci tutti e tre i risultati con `… AS new ON DUPLICATE KEY UPDATE …`.
2. `best = GREATEST(scores.best, new.best)`, `games = scores.games + 1`.
3. `RANK() OVER (ORDER BY best DESC)`.

## Test names
- Classifica
