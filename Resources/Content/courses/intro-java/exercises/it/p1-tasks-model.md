---
id: java-proj-tasks-1
title: "Gestore di attività 1/3: modello e comandi"
---
## Description
Il programma legge un comando per riga dallo standard input. Implementa:

- un enum `Priority` (`HIGH`, `MEDIUM`, `LOW`) e un record `Task(int id, String title, Priority priority, boolean done)`;
- una classe `TaskList` che assegna gli id a partire da 1 e restituisce le sue attività come lista non modificabile;
- `add <priorità> <parole del titolo…>` → stampa `added <id>`;
- `list` → stampa ogni attività come `1. [ ] Buy milk (high)` (`[x]` quando è fatta), in ordine di inserimento.

Le righe vuote vengono ignorate.

## Objective
Modellare i dati con un record e un enum, e analizzare comandi semplici.

## Explanation
Il record contiene i dati immutabili dell'attività; `TaskList` possiede la lista modificabile e ne consegna una copia (`List.copyOf`) così chi chiama non può modificarla alle sue spalle. `split("\\s+", 3)` mantiene gli spazi del titolo nella terza parte.

## Hints
1. `record Task(int id, String title, Priority priority, boolean done)` con un metodo che formatta la riga.
2. Dividi con `line.split("\\s+", 3)`: comando, priorità, titolo.
3. `Priority.valueOf(parts[1].toUpperCase())` converte il testo.

## Test names
- Aggiunta ed elenco
