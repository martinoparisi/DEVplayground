---
id: html-ex-profile-card
title: Scheda profilo
---
## Description
Costruisci una piccola scheda profilo dentro il `<body>`:

- un'immagine con `src="avatar.png"` e un testo `alt` **descrittivo** (almeno 10 caratteri; il file non esiste, quindi nell'anteprima vedrai il testo alternativo);
- un titolo `<h2>` con un nome;
- un paragrafo che contenga almeno una parola in `<strong>`;
- un link email (`href` che inizia con `mailto:`) il cui testo **non** sia «click here»;
- un link a `https://developer.mozilla.org` che si apra in una nuova scheda.

## Objective
Usare link, immagini ed elementi di testo significativi.

## Explanation
`alt` descrive l'immagine per chi non può vederla. Il testo del link deve descrivere la destinazione. `target="_blank"` apre una nuova scheda.

## Hints
1. `<img src="avatar.png" alt="...">` — descrivi cosa mostra la foto.
2. I link email usano `href="mailto:indirizzo"`.
3. Aggiungi `target="_blank"` al link di MDN.

## Test names
- Immagine con alt descrittivo
- Titolo
- Testo strong in un paragrafo
- Link email descrittivo
- Link a MDN in una nuova scheda
