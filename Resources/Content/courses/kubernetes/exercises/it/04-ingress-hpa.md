---
id: k8s-ex-ingress-hpa
title: Ingress e autoscaling
---
## Description
Scrivi due documenti:

1. un Ingress `store` (classe `nginx`) per l'host `store.example.com` con TLS dal Secret `store-tls`, che instradi il percorso `/api` (Prefix) verso il Service `api` porta `80` e `/` (Prefix) verso il Service `frontend` porta `80`;
2. un HorizontalPodAutoscaler `api` (`autoscaling/v2`) che scali il Deployment `api` tra `3` e `12` repliche al `60`% di utilizzo medio della CPU.

## Objective
Esporre i service via HTTP e scalarli automaticamente.

## Explanation
L'Ingress associa un host a due Service in base al prefisso del percorso (il più specifico `/api` è elencato per primo), con il TLS terminato usando il certificato in `store-tls`. L'HPA mantiene la CPU media dell'API vicina al 60% delle sue request entro 3–12 repliche.

## Hints
1. I backend dell'Ingress usano `service: { name, port: { number } }`.
2. TLS: `tls: - hosts: [store.example.com] secretName: store-tls`.
3. HPA: `scaleTargetRef`, `minReplicas`, `maxReplicas`, e una metrica `Resource` con `averageUtilization`.

## Test names
- Instradamento dell'Ingress
- Autoscaler
