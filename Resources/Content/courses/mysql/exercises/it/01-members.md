---
id: my-ex-members
title: Tabella dei membri
---
## Description
Crea `members` con `id` (chiave primaria INT AUTO_INCREMENT), `email` (VARCHAR(255), obbligatoria, unica), `plan` (ENUM `'free'`, `'pro'`, `'team'`, predefinito `'free'`) e `credits` (DECIMAL(8,2), predefinito 0). Inserisci:

- `ada@example.com` con il piano `pro` e 12.50 crediti;
- `bob@example.com` con piano e crediti predefiniti;
- `eve@example.com` con il piano `team` e 3 crediti.

Restituisci `id, email, plan, credits` ordinati per `id`.

## Objective
Usare i tipi di MySQL, AUTO_INCREMENT, ENUM e i valori predefiniti.

## Explanation
AUTO_INCREMENT numera le righe 1, 2, 3; i valori predefiniti riempiono piano e crediti di bob; `DECIMAL(8,2)` stampa esattamente due decimali.

## Hints
1. `id INT AUTO_INCREMENT PRIMARY KEY` — non inserire gli id.
2. `plan ENUM('free', 'pro', 'team') NOT NULL DEFAULT 'free'`.
3. Inserisci bob solo con la sua email così si applicano i valori predefiniti.

## Test names
- Righe
- Definizioni delle colonne
