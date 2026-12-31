---
id: rust-ex-longest-word
title: Sistema il prestito
---
## Description
`longest` dovrebbe restituire la parola più lunga di una frase (la prima in caso di parità) **senza prendere la proprietà** della frase, così `main` può ancora usarla dopo. Il codice di partenza non compila: correggilo in modo che il programma stampi entrambe le righe.

## Objective
Prendere in prestito con `&str` e restituire una slice presa in prestito dall'input.

## Explanation
Accettare una `String` sposta la frase dentro `longest`, quindi `main` non può più usarla. Accettare `&str` invece la prende in prestito; il `&str` restituito punta dentro la stessa frase, che in `main` è ancora viva.

## Hints
1. Leggi l'errore del compilatore: «borrow of moved value: `sentence`».
2. Cambia il parametro in `&str` e passa `&sentence`.
3. Puoi restituire `best` direttamente come `&str` — non serve allocare nulla.

## Test names
- Output del programma
