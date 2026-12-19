---
id: ts-ex-update-user
title: Aggiornamenti parziali tipizzati
---
## Description
Data l'interface `User`, definisci un tipo `UserPatch` che permetta di aggiornare qualsiasi campo **tranne `id`**, con ogni campo facoltativo, e implementa `applyPatch(user: User, patch: UserPatch): User` che restituisca un **nuovo** utente (non modificare l'originale).

Usa i tipi di utilità — non scrivere a mano le proprietà di `UserPatch`.

## Objective
Ricavare tipi da altri tipi con Partial e Omit.

## Explanation
`Omit<User, "id">` toglie l'id; `Partial<...>` rende facoltativi i campi rimanenti. Lo spread in un nuovo oggetto lascia intatto l'originale.

## Hints
1. Togli `id` con `Omit<User, "id">`.
2. Racchiudilo in `Partial<...>` per rendere facoltativi i campi.
3. Restituisci `{ ...user, ...patch }`.

## Test names
- Applica la patch senza modificare l'originale
- id non si può modificare (errore di tipo atteso)
