---
id: react-ex-user-list
title: Utenti da un'API
---
## Description
Scarica gli utenti dall'API di pratica (`${PRACTICE_API}/users`) quando il componente viene montato e mostrali come lista:

- durante il caricamento, mostra `<p class="loading">Loading…</p>`;
- poi mostra `<ul class="users">` con un `<li>` per utente contenente `nome (città)`, ordinati per nome;
- se la richiesta fallisce, mostra `<p class="error">` con il messaggio.

## Objective
Scaricare dati in useEffect e gestire lo stato di caricamento/errore/successo.

## Explanation
L'effetto viene eseguito una volta (`[]`) dopo il primo render. Finché i dati non arrivano il componente mostra il paragrafo di caricamento; poi memorizza gli utenti ordinati e passa alla lista. Il flag `ignore` evita di aggiornare lo stato dopo che il componente non c'è più.

## Hints
1. Aggiungi `const [status, setStatus] = useState("loading")`.
2. In `useEffect(() => { … }, [])`, chiama `fetch(\`${PRACTICE_API}/users\`)` e `.json()`.
3. Ordina una copia con `[...data].sort((a, b) => a.name.localeCompare(b.name))`.

## Test names
- Mostra gli utenti ordinati per nome
- Nessun messaggio di caricamento dopo l'arrivo dei dati
