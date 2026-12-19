---
id: html-ex-skeleton
title: Un documento come si deve
---
## Description
La pagina qui sotto mostra del testo, ma non è un vero documento HTML5. Riscrivila in modo che abbia:

- il doctype HTML5 e un elemento `<html>` con `lang="en"`;
- un `<head>` con `<meta charset="utf-8">`, il meta tag viewport e il titolo **Study plan**;
- un `<body>` con esattamente un `<h1>` con il testo **Study plan**, seguito dai due paragrafi.

## Objective
Scrivere lo scheletro standard di HTML5.

## Explanation
Il doctype attiva la modalità standard, `lang` aiuta le tecnologie assistive, l'head contiene i metadati, e il titolo visibile diventa un vero `<h1>` invece di testo sparso.

## Hints
1. Inizia con `<!doctype html>` e racchiudi tutto in `<html lang="en">`.
2. I metadati (charset, viewport, title) vanno nell'`<head>`; il contenuto visibile nel `<body>`.
3. Trasforma il testo sparso «Study plan» in `<h1>Study plan</h1>`.

## Test names
- La lingua è l'inglese
- Titolo
- Meta charset e viewport
- Un solo h1 con il titolo della pagina
- Paragrafi mantenuti
