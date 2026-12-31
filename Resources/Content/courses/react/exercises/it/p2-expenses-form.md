---
id: react-proj-expenses-2
title: "Gestore delle spese 2/3: un form validato"
---
## Description
Permetti all'utente di aggiungere spese:

- tieni le spese nello stato, partendo da `EXPENSES`;
- aggiungi un `<form class="add">` con `<input name="description">`, `<input name="amount" type="number">` controllati, un `<select name="category">` (`Food`, `Transport`, `Fun`, `Other`, predefinito `Food`) e un pulsante `Add`;
- all'invio, mostra `<p class="error">Description is required</p>` per una descrizione vuota, oppure `<p class="error">Amount must be greater than zero</p>` quando l'importo non è un numero positivo — e non aggiungere nulla;
- altrimenti aggiungi la spesa **in cima** alla tabella con la data di oggi (`YYYY-MM-DD`) e un nuovo id unico, svuota descrizione e importo, e togli l'errore. Il totale si aggiorna da solo.

## Objective
Gestire un form controllato, validare l'input e aggiornare una lista in modo immutabile.

## Explanation
Il form possiede i suoi valori in bozza e comunica una spesa completa tramite la callback `onAdd`: la lista resta in `App`, l'unico componente che la modifica. `[newItem, ...expenses]` crea un nuovo array, così React vede la modifica; il totale è ancora ricavato, mai memorizzato.

## Hints
1. `const [expenses, setExpenses] = useState(EXPENSES);` in `App`.
2. Nel form, un `useState` per campo; `event.preventDefault()` in `onSubmit`, poi valida con `description.trim()` e `Number(amount) > 0`.
3. Nuovo id: `Math.max(0, ...expenses.map(e => e.id)) + 1`; data: `new Date().toISOString().slice(0, 10)`.

## Test names
- Un input non valido mostra un errore e non aggiunge nulla
- Una spesa valida va in cima
