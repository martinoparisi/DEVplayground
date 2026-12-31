---
id: java-proj-tasks-2
title: "Gestore di attività 2/3: done, remove ed errori"
---
## Description
Aggiungi comandi e rendi robusto il programma:

- `done <id>` segna un'attività come fatta → `done <id>`; `remove <id>` la cancella → `remove <id>`;
- un'attività inesistente → `error: no task <id>`; un id che non è un numero → `error: invalid id <testo>`;
- `add` con una priorità sconosciuta → `error: unknown priority <testo>`; `add` senza titolo → `error: usage add <priority> <title>`;
- qualsiasi altro comando → `error: unknown command <nome>`.

Il programma non deve mai andare in crash con un input sbagliato.

## Objective
Validare l'input e segnalare gli errori invece di andare in crash.

## Explanation
Ogni tipo di fallimento viene catturato dove avviene: `NumberFormatException` per gli id, `IllegalArgumentException` da `valueOf` per le priorità, e controlli sulla lunghezza per gli argomenti mancanti. I record sono immutabili, quindi segnare un'attività come fatta la sostituisce con un nuovo record.

## Hints
1. Sposta la gestione dei comandi in un metodo `run(list, line)` con ritorni anticipati per gli errori.
2. Cattura `NumberFormatException` attorno a `Integer.parseInt`.
3. `tasks.removeIf(t -> t.id() == id)` restituisce se è stato tolto qualcosa.

## Test names
- Done e remove
- Gli errori non causano mai crash
