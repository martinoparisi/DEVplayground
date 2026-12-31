---
id: k8s-ex-probes
title: Configurazione, probe e risorse
---
## Description
Completa la spec del container del Deployment `worker` in modo che:

- `LOG_LEVEL` venga dalla ConfigMap `worker-config` (chiave `LOG_LEVEL`) e `API_TOKEN` dal Secret `worker-secrets` (chiave `API_TOKEN`);
- una **readinessProbe** faccia una GET HTTP su `/ready` porta `9000`, e una **livenessProbe** su `/live` porta `9000` con `initialDelaySeconds: 15`;
- le risorse richiedano `cpu: 250m` e `memory: 256Mi`, e limitino la memoria a `512Mi`.

## Objective
Iniettare la configurazione e rendere il pod osservabile e limitato.

## Explanation
I valori arrivano da oggetti del cluster invece che dal manifest stesso (nessun segreto scritto nel codice), le probe dicono a Kubernetes quando instradare il traffico e quando riavviare, e request/limit rendono prevedibile la pianificazione.

## Hints
1. Usa `valueFrom.configMapKeyRef` e `valueFrom.secretKeyRef` — togli il token scritto in chiaro.
2. Le probe usano `httpGet: { path, port }`.
3. `resources.requests` e `resources.limits` sotto il container.

## Test names
- Configurazione dal cluster
- Probe
- Risorse
- Nessun segreto scritto nel codice
