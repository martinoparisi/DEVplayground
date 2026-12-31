---
id: k8s-ex-deployment
title: Un manifest di Deployment
---
## Description
Scrivi `deployment.yaml`: un Deployment chiamato `web` con **3** repliche di un pod con l'etichetta `app: web`, che esegue un container `nginx` dall'immagine `nginx:1.27` in ascolto sulla porta `80`. Il selettore deve corrispondere alle etichette del modello del pod.

## Objective
Scrivere un Deployment valido con selettore ed etichette corrispondenti.

## Explanation
I Deployment stanno nel gruppo API `apps/v1`. Il selettore (`matchLabels: app: web`) deve corrispondere alle etichette del modello, altrimenti l'API server rifiuta il manifest.

## Hints
1. `apiVersion: apps/v1`, `kind: Deployment`.
2. `spec.selector.matchLabels` e `spec.template.metadata.labels` entrambi `app: web`.
3. Il container va sotto `spec.template.spec.containers`.

## Test names
- Tipo e repliche
- Il selettore corrisponde al modello
- Container
