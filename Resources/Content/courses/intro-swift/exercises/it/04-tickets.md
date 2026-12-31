---
id: swift-ex-tickets
title: Trasferimenti validati
---
## Description
Completa `transfer(_:from:to:)`, che sposta denaro tra due conti (un dizionario nome → saldo):

- lancia `TransferError.unknownAccount(name)` se uno dei due conti non esiste (controlla prima `from`);
- lancia `TransferError.invalidAmount` se `amount <= 0`;
- lancia `TransferError.insufficientFunds(available:)` se il saldo di origine è troppo basso;
- altrimenti aggiorna entrambi i saldi.

## Objective
Lanciare errori specifici con `guard` e lasciare i dati invariati quando si verifica un errore.

## Explanation
Ogni controllo avviene prima di qualsiasi modifica, quindi un errore lanciato lascia intatti entrambi i saldi. `guard let` spacchetta il saldo di origine ed esce subito quando manca.

## Hints
1. `guard let source = accounts[from] else { throw ... }`.
2. Prima valida tutto, poi modifica il dizionario.
3. Usa `accounts[to, default: 0] += amount` per sommare senza spacchettamento forzato.

## Test names
- Trasferimento riuscito
- Gli errori lasciano invariati i saldi
