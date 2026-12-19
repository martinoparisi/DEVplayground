---
id: py-ex-unique-words
title: Parole distinte
---
## Description
Leggi una riga di parole separate da spazi. Le parole sono uguali indipendentemente da maiuscole e minuscole (`The` e `the` contano una volta).

Stampa il numero di parole distinte, poi le parole distinte in minuscolo, in ordine alfabetico e separate da `, `.

```text
the cat and The hat
```
→
```text
4
and, cat, hat, the
```

## Objective
Usare un set per eliminare i duplicati.

## Explanation
Mettere in minuscolo prima di aggiungere al set rende identiche `The` e `the`. I set non sono ordinati, quindi `sorted` dà l'ordine stabile richiesto.

## Hints
1. Un set tiene una sola copia di ogni valore.
2. Metti in minuscolo ogni parola prima di aggiungerla: `w.lower()`.
3. `", ".join(sorted(distinct))` le stampa in ordine alfabetico.

## Test names
- Maiuscole e minuscole
- Tutte uguali
