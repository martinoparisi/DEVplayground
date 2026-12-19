---
id: go-ex-stringer
title: Un tipo denaro stampabile
---
## Description
Crea un tipo `Money` che memorizzi un importo in **centesimi** (`int64`) e implementi `fmt.Stringer`, in modo che `fmt.Println(Money(123456))` stampi `€1,234.56`. Gli importi negativi si stampano come `-€12.05`. Le migliaia sono separate da virgole.

Aggiungi anche un metodo `Add(other Money) Money`.

## Objective
Definire un tipo con nome, aggiungere metodi e soddisfare implicitamente un'interface.

## Explanation
Poiché `Money` ha un metodo `String() string` soddisfa `fmt.Stringer`, e ogni funzione di stampa di `fmt` lo usa automaticamente. Lavorare in centesimi interi evita gli errori di arrotondamento della virgola mobile.

## Hints
1. `func (m Money) String() string { ... }` è tutto ciò che serve a `fmt`.
2. Dividi in euro (`m / 100`) e centesimi (`m % 100`, stampati con `%02d`).
3. Inserisci le virgole nelle cifre degli euro da destra, ogni tre caratteri.

## Test names
- Formattazione
- Add
