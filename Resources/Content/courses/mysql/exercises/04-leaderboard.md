---
id: my-ex-leaderboard
title: Upserted leaderboard
kind: write
difficulty: intermediate
runtime: mysql
lesson: my-modern
skills: my-modern
ordered: true
---
## Description
The starter creates `scores(player PRIMARY KEY, best INT, games INT)`. New results arrive: `ada 70`, `bob 95`, `cy 60`. Write **one** upsert so that for each player `games` increases by 1 and `best` keeps the higher of the old and new score (new players start with `games = 1`).

Then return `player, best, games, position` where `position` is the `RANK()` by `best` descending, ordered by position then player.

## Objective
Combine ON DUPLICATE KEY UPDATE with a window function.

## Starter
```sql
CREATE TABLE scores (player VARCHAR(50) PRIMARY KEY, best INT NOT NULL, games INT NOT NULL);
INSERT INTO scores VALUES ('ada', 80, 3), ('bob', 90, 1);

INSERT INTO scores VALUES ('cy', 60, 1);
SELECT player, best, games FROM scores ORDER BY best DESC;
```

## Solution
```sql
CREATE TABLE scores (player VARCHAR(50) PRIMARY KEY, best INT NOT NULL, games INT NOT NULL);
INSERT INTO scores VALUES ('ada', 80, 3), ('bob', 90, 1);

INSERT INTO scores (player, best, games) VALUES ('ada', 70, 1), ('bob', 95, 1), ('cy', 60, 1) AS new
ON DUPLICATE KEY UPDATE best = GREATEST(scores.best, new.best), games = scores.games + 1;

SELECT player, best, games, RANK() OVER (ORDER BY best DESC) AS position
FROM scores
ORDER BY position, player;
```

## Explanation
The row alias `new` holds the incoming values; `GREATEST` keeps the better score and `games` is incremented. The window function ranks without collapsing rows.

## Hints
1. Insert all three results with `… AS new ON DUPLICATE KEY UPDATE …`.
2. `best = GREATEST(scores.best, new.best)`, `games = scores.games + 1`.
3. `RANK() OVER (ORDER BY best DESC)`.

## Tests
```test name="Leaderboard"
```
