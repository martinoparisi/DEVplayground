---
id: dk-ex-cache
title: Sistema la cache degli strati
---
## Description
Questo Dockerfile reinstalla ogni dipendenza npm ogni volta che cambia un qualsiasi file sorgente. Riordinalo in modo che `package.json` e `package-lock.json` vengano copiati e `npm ci` venga eseguito **prima** di copiare il resto del sorgente. Mantieni tutto il resto, e usa `npm ci` (non `npm install`).

## Objective
Ordinare le istruzioni per sfruttare al massimo la cache degli strati.

## Explanation
Gli strati restano in cache finché un input non cambia. Copiare prima solo il manifest e il lock file significa che il costoso strato di `npm ci` viene riusato finché non cambiano le dipendenze; le modifiche al sorgente invalidano solo il `COPY . .` finale.

## Hints
1. Copia prima solo `package.json package-lock.json ./`.
2. Poi `RUN npm ci` (installazioni riproducibili dal lock file).
3. Solo dopo `COPY . .`.

## Test names
- Manifest copiato prima dell'installazione
- Niente npm install
- Mantiene il resto
