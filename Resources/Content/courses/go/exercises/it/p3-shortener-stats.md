---
id: go-proj-shortener-3
title: "Accorciatore di URL 3/3: statistiche e concorrenza"
---
## Description
Un server reale gestisce le richieste in modo concorrente, quindi lo store deve poter essere usato in sicurezza da molte goroutine.

- Proteggi ogni accesso alle map e ai contatori dello store con un `sync.Mutex`.
- Aggiungi `func (s *Store) Stats(code string) (Link, error)` che restituisca una **copia** del link (oppure `ErrNotFound`).
- Aggiungi `GET /stats/{code}`: `200` con `{"code":"g8","url":"https://go.dev","visits":2}`, oppure `404 {"error":"not found"}`. Dai a `Link` i tag JSON `code`, `url`, `visits`.

## Objective
Rendere lo stato condiviso sicuro per le richieste concorrenti.

## Explanation
Le map in Go non sono sicure per le scritture concorrenti — il runtime va perfino in crash apposta quando le rileva — e `Visits++` è una lettura-modifica-scrittura che perde aggiornamenti. Tenere un mutex per ogni operazione le rende atomiche. Restituire una copia da `Stats` significa che nessuno può leggere o cambiare un `Link` senza il lock.

## Hints
1. Aggiungi `mu sync.Mutex` a `Store`; inizia ogni metodo con `s.mu.Lock()` e `defer s.mu.Unlock()`.
2. `Stats` restituisce `*link` (una copia della struct), non il puntatore.
3. `"GET /stats/{code}"` non va in conflitto con `"GET /{code}"`: gli schemi corrispondono a segmenti interi del percorso.

## Test names
- Endpoint delle statistiche
- Sicuro con la concorrenza
