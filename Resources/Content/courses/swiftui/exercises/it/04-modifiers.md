---
id: sui-ex-modifiers
title: I modificatori avvolgono le view
---
## Description
Modella il sistema dei modificatori di SwiftUI per calcolare delle **dimensioni**. Un protocollo `Shape` ha `func size() -> (width: Int, height: Int)`.

- `Box(width:height:)` ha una dimensione fissa;
- `padding(_ amount: Int)` restituisce un involucro che aggiunge `amount` su ogni lato;
- `frame(width: Int?, height: Int?)` restituisce un involucro la cui dimensione è il valore dato dove non è nil, altrimenti quella del figlio;
- `border()` restituisce un involucro che aggiunge 1 su ogni lato.

Implementali in un'estensione del protocollo così si possono concatenare in qualsiasi ordine: `Box(width: 10, height: 5).padding(2).frame(width: 30, height: nil)`.

## Objective
Vedere perché l'ordine dei modificatori cambia il layout: ogni modificatore avvolge il risultato dei precedenti.

## Explanation
Ogni modificatore restituisce una nuova figura che contiene la precedente, quindi `a.padding(2).border()` misura il bordo attorno al padding, mentre `a.border().padding(2)` misura il padding attorno al bordo — lo stesso motivo per cui `.padding().background()` e `.background().padding()` appaiono diversi in SwiftUI.

## Hints
1. Crea struct involucro (`Padded`, `Framed`) che contengono `child: any Shape`.
2. Il `size()` di ogni involucro chiede prima al figlio, poi aggiusta.
3. Aggiungi i modificatori in `extension Shape` restituendo `any Shape`.

## Test names
- L'ordine conta
