---
id: react-proj-expenses-1
title: "Gestore delle spese 1/3: componenti e liste"
---
## Description
`EXPENSES` contiene quattro spese di esempio. Mostrale:

- una `<table class="expenses">` con una riga di intestazione e, in `<tbody>`, un `<tr>` per spesa con quattro celle: data, descrizione, categoria e importo;
- la cella dell'importo ha la classe `amount` e mostra gli euro con due decimali, per esempio `€42.50` — scrivi una funzione `formatEuro(amount)`;
- sotto la tabella, `<p class="total">Total: €82.75</p>` con la somma di tutti gli importi.

Dividi la UI in un componente `ExpenseRow` (una riga, riceve `expense` come prop) e un componente `ExpenseTable` (riceve `expenses`).

## Objective
Costruire una UI da piccoli componenti che ricevono dati tramite le props.

## Explanation
Ogni componente è una funzione delle sue props. `ExpenseTable` trasforma l'array in righe con una `key` stabile (l'id), e il totale viene calcolato durante il render con `reduce` — non serve ancora uno stato perché non cambia nulla.

## Hints
1. `function ExpenseRow({ expense }) { return <tr>…</tr>; }`
2. Nella tabella: `{expenses.map(e => <ExpenseRow key={e.id} expense={e} />)}`.
3. `"€" + amount.toFixed(2)` formatta l'importo; `EXPENSES.reduce((sum, e) => sum + e.amount, 0)` è il totale.

## Test names
- Una riga per spesa
- Gli importi hanno due decimali
- Totale
