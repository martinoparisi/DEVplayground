---
id: html-ex-signup-form
title: Form di iscrizione
---
## Description
Crea un `<form>` di iscrizione con:

- un campo **email** (`type="email"`, `name="email"`, obbligatorio);
- un campo **password** (`type="password"`, `name="password"`, obbligatorio, almeno 8 caratteri con `minlength`);
- una **casella di controllo** `name="terms"` che deve essere selezionata (obbligatoria);
- un pulsante di invio.

Ogni input deve avere una `<label>` associata.

## Objective
Costruire un form accessibile con la validazione integrata.

## Explanation
Tipi di input specifici e attributi di validazione permettono al browser di aiutare l'utente; le etichette rendono ogni campo comprensibile e cliccabile.

## Hints
1. Dai a ogni input un `id` e una `<label for="...">` con lo stesso valore (oppure racchiudi la casella nella sua etichetta).
2. Usa `type="email"`, `type="password"` e `type="checkbox"`, ciascuno con un `name`.
3. Aggiungi `required` a tutti e tre e `minlength="8"` alla password.

## Test names
- Campo email
- Campo password
- Casella dei termini
- Ogni input ha un'etichetta
- Non valido se vuoto
- Pulsante di invio
