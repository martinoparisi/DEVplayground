---
id: lx-ex-cleanup
title: Ripulire e archiviare i log
---
## Description
I test creano un albero `logs` con file `.log` (alcuni vuoti, alcuni con spazi nel nome) e altri file. Scrivi una funzione `archive_logs` che:

1. cancelli ogni file `.log` **vuoto** sotto `logs` (a qualsiasi profondità);
2. crei `logs.tar.gz` con i file `.log` rimanenti (percorsi come li trova `find logs …`);
3. stampi il numero di file archiviati come `archived N`.

Non toccare i file che non sono `.log`. Gestisci i nomi con spazi.

## Objective
Combinare i test di find, la cancellazione e tar gestendo i nomi dei file in sicurezza.

## Explanation
`-empty -delete` toglie i log vuoti in una sola passata. I nomi rimanenti vengono raccolti (ordinati per un ordine stabile nell'archivio) e passati a `tar -T` (un elenco di file), il che evita i problemi di divisione delle parole con gli spazi.

## Hints
1. `find logs -type f -name '*.log' -empty -delete`.
2. Costruisci un elenco dei file `.log` rimanenti e passalo a `tar -czf logs.tar.gz -T list`.
3. Conta le righe dell'elenco.

## Test names
- Contenuto dell'archivio
