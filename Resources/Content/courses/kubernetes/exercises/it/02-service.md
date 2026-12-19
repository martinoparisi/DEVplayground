---
id: k8s-ex-service
title: Deployment più Service
---
## Description
In un solo file con due documenti (separati da `---`):

1. un Deployment `api` con 2 repliche, pod con le etichette `app: api` e `tier: backend`, container `api` dall'immagine `ghcr.io/example/api:2.0.0` sulla porta `8000`;
2. un Service `api` di tipo `ClusterIP` che seleziona `app: api`, esponendo la porta `80` verso la target port `8000`.

## Objective
Collegare un Service ai pod di un Deployment tramite le etichette.

## Explanation
Il selettore del Service corrisponde a un'etichetta che hanno i pod (`app: api`), quindi i suoi endpoint sono esattamente i pod pronti del Deployment. I client nel cluster chiamano `http://api` sulla porta 80.

## Hints
1. Separa i due manifest con una riga che contiene solo `---`.
2. Al selettore del Service basta `app: api` (un sottoinsieme delle etichette dei pod).
3. `ports: - port: 80 targetPort: 8000`.

## Test names
- Deployment
- Service
