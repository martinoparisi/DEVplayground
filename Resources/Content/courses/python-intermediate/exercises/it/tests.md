---
id: py2-ex-tests
title: Test che trovano i bug
---
## Description
`is_strong(password)` accetta le password con **almeno 8 caratteri**, una cifra, una lettera maiuscola e una minuscola. Scrivi `PasswordTests`, un `unittest.TestCase`, che la verifichi a fondo.

Il controllo automatico esegue i tuoi test più volte: sulla funzione corretta (devono passare tutti) e su cinque versioni sottilmente sbagliate — controllo della lunghezza mancante, `> 8` invece di `>= 8` e ciascuna regola sui caratteri mancante. I tuoi test devono **fallire** per ogni versione sbagliata. Pensa ai casi limite!

## Objective
Progettare test che passano per il codice corretto e trovano bug realistici.

## Explanation
Ogni regola ha bisogno di un test che violi *solo* quella regola ("Abcdefgh" ha tutto tranne una cifra), così un controllo mancante fa fallire esattamente quel test. Il test sul limite con esattamente 8 caratteri è quello che trova `> 8`: i limiti sono dove vivono i bug di uno in più o in meno. Un test con una password forte assicura che i test non rifiutino semplicemente tutto.

## Hints
1. Un test con una password valida, e un test per ogni regola in cui solo quella regola è violata.
2. Testa il limite: una password valida di esattamente 8 caratteri.
3. Usa `assertTrue(is_strong(...))` e `assertFalse(is_strong(...))`.

## Test names
- I tuoi test trovano i bug
