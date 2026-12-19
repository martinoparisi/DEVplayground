---
id: py-ex-word-count
title: Frequenza delle parole
---
## Description
Leggi una riga di testo e stampa quante volte compare ogni parola, **nell'ordine in cui ogni parola compare per la prima volta**, una per riga come `word: count`.

Le parole non distinguono maiuscole e minuscole, e i segni di punteggiatura `. , ! ?` attaccati alle parole vanno ignorati.

```text
Go, go, GO! Stop.
```
→
```text
go: 3
stop: 1
```

## Objective
Contare le occorrenze con un dizionario.

## Explanation
`strip(".,!?")` toglie quei caratteri da entrambe le estremità di ogni parola. I dizionari ricordano l'ordine di inserimento, quindi iterare `items()` stampa le parole nell'ordine di prima apparizione.

## Hints
1. Ripulisci ogni parola: `raw.strip(".,!?").lower()`.
2. Lo schema del conteggio: `counts[word] = counts.get(word, 0) + 1`.
3. Cicla su `counts.items()` per stampare `word: count`.

## Test names
- Parole ripetute
- Punteggiatura e maiuscole
