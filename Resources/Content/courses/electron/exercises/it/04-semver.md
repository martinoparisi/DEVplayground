---
id: el-ex-semver
title: Controllo degli aggiornamenti con semver
---
## Description
Scrivi `compareVersions(a, b)` che restituisca `-1`, `0` o `1` per versioni semantiche come `1.4.2`, `v2.0.0` o `2.0.0-beta.3`:

- confronta MAJOR, MINOR, PATCH numericamente;
- una versione **con** un tag di pre-release è inferiore alla stessa versione senza (`2.0.0-rc.1 < 2.0.0`);
- due tag di pre-release si confrontano parte per parte (divisi su `.`): le parti numeriche numericamente, quelle testuali in ordine alfabetico, i numeri prima del testo.

Poi scrivi `latestUpdate(current, releases, allowPrerelease = false)` che restituisca il rilascio più recente più nuovo di `current` (saltando le pre-release a meno che non siano ammesse), oppure `null`.

## Objective
Implementare un ordinamento corretto delle versioni per un sistema di aggiornamento automatico.

## Explanation
Decide prima la parte numerica. Solo quando è uguale contano i tag di pre-release: l'assenza di tag batte qualsiasi tag, altrimenti si confrontano campo per campo secondo le regole SemVer. Ordinare con il comparatore e prendere l'ultimo elemento dà il rilascio idoneo più recente.

## Hints
1. Togli una `v` iniziale, separa la parte principale dalla pre-release al primo `-`.
2. Confronta i tre numeri; poi gestisci «ha la pre-release contro no».
3. Confronta gli identificatori di pre-release parte per parte (i numeri prima del testo).

## Test names
- Ordinamento
- Ultimo aggiornamento
