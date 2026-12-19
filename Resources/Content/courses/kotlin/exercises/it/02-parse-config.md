---
id: kt-ex-parse-config
title: Configurazione sicura rispetto ai null
---
## Description
`settings` associa chiavi a stringhe grezze (i valori possono mancare o essere malformati). Scrivi `fun port(settings: Map<String, String?>): Int` che restituisca il valore di `"port"` come intero quando è un numero valido tra 1 e 65535, e `8080` altrimenti. Non usare `!!` e non lanciare eccezioni.

## Objective
Concatenare `?.`, `toIntOrNull`, `takeIf` e `?:`.

## Explanation
Ogni passo può produrre `null`: chiave mancante, valore null, non un numero, o fuori intervallo (`takeIf` restituisce null quando la condizione non vale). L'operatore Elvis fornisce il valore predefinito una sola volta, alla fine.

## Hints
1. `settings["port"]` è già nullable: prosegui con `?.`.
2. `toIntOrNull()` converte senza lanciare eccezioni.
3. `takeIf { it in 1..65535 }` trasforma in null i numeri non validi; termina con `?: 8080`.

## Test names
- Valido e mancante
- Valori malformati
