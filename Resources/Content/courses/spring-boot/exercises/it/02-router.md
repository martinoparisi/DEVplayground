---
id: sb-ex-router
title: Routing guidato dalle annotazioni
---
## Description
Implementa `Dispatcher.handle(String method, String path)` per controller annotati con `@Mapping(method = "GET", path = "/books/{id}")`:

- trova il metodo del controller il cui metodo HTTP corrisponde e il cui schema di percorso corrisponde al percorso della richiesta; `{nome}` corrisponde a un segmento del percorso;
- chiamalo con i valori catturati in ordine; i parametri dichiarati come `long` ricevono `Long.parseLong(value)`, i parametri `String` il valore grezzo;
- restituisci `"<stato> <corpo>"`: `200` con il valore restituito dal metodo; `404 Not Found` quando nessun percorso corrisponde; `405 Method Not Allowed` quando il percorso corrisponde ma il metodo no; `400 Bad Request` quando un parametro `long` non è un numero.

Lo standard input contiene una richiesta per riga (`GET /books/2`).

## Objective
Usare le annotazioni a runtime e la reflection per smistare le richieste come Spring MVC.

## Explanation
Il percorso di ogni mapping diventa un'espressione regolare con un gruppo di cattura per ogni `{variabile}`. Ricordare se qualche percorso ha corrisposto distingue il 404 (la risorsa non esiste) dal 405 (la risorsa esiste, metodo sbagliato). I tipi dei parametri guidano la conversione, proprio come gli argument resolver di Spring.

## Hints
1. Trasforma `/books/{id}` nella regex `/books/([^/]+)` con `replaceAll("\\{\\w+}", "([^/]+)")`.
2. Tieni traccia se qualche percorso ha corrisposto per restituire 405 invece di 404.
3. Converti gli argomenti in base a `getParameterTypes()`; cattura `NumberFormatException` per il 400.

## Test names
- Routing
- Errori
