---
id: node-ex-env-config
title: Analizzare un file .env
---
## Description
Lo standard input contiene un file in stile `.env`. Trasformalo in un oggetto e stampalo come JSON con le chiavi in ordine alfabetico (`JSON.stringify(result)` di un oggetto costruito in ordine):

- righe `CHIAVE=valore`; gli spazi attorno a chiave e valore vengono tolti;
- le righe vuote e quelle che iniziano con `#` vengono ignorate;
- i valori tra virgolette doppie perdono le virgolette;
- `true`/`false` diventano booleani, e i valori fatti solo di cifre diventano numeri.

## Objective
Leggere lo stdin in Node, elaborare le righe e produrre JSON.

## Explanation
`readFileSync(0)` legge il descrittore di file 0, lo standard input. Dividere al **primo** `=` mantiene intatti i valori che contengono `=`. I valori tra virgolette restano stringhe anche se sembrano numeri.

## Hints
1. Leggi lo stdin con `readFileSync(0, "utf8")` e dividi su `"\n"`.
2. Usa `line.indexOf("=")` e `slice` così i valori possono contenere `=`.
3. Costruisci un oggetto ordinato con `Object.fromEntries(Object.entries(obj).sort(...))`.

## Test names
- File tipico
- Input vuoto
