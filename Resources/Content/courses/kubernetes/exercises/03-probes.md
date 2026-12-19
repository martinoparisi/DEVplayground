---
id: k8s-ex-probes
title: Config, probes and resources
kind: write
difficulty: intermediate
runtime: config
lesson: k8s-config
skills: k8s-config
---
## Description
Complete the container spec of the `worker` Deployment so that:

- `LOG_LEVEL` comes from ConfigMap `worker-config` (key `LOG_LEVEL`) and `API_TOKEN` from Secret `worker-secrets` (key `API_TOKEN`);
- a **readinessProbe** does an HTTP GET on `/ready` port `9000`, and a **livenessProbe** on `/live` port `9000` with `initialDelaySeconds: 15`;
- resources request `cpu: 250m` and `memory: 256Mi`, and limit memory to `512Mi`.

## Objective
Inject configuration and make the pod observable and bounded.

## Starter
```yaml file=worker.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: worker
spec:
  replicas: 1
  selector:
    matchLabels:
      app: worker
  template:
    metadata:
      labels:
        app: worker
    spec:
      containers:
        - name: worker
          image: ghcr.io/example/worker:3.1.0
          env:
            - name: API_TOKEN
              value: "hard-coded-token"
```

## Solution
```yaml file=worker.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: worker
spec:
  replicas: 1
  selector:
    matchLabels:
      app: worker
  template:
    metadata:
      labels:
        app: worker
    spec:
      containers:
        - name: worker
          image: ghcr.io/example/worker:3.1.0
          env:
            - name: LOG_LEVEL
              valueFrom:
                configMapKeyRef:
                  name: worker-config
                  key: LOG_LEVEL
            - name: API_TOKEN
              valueFrom:
                secretKeyRef:
                  name: worker-secrets
                  key: API_TOKEN
          readinessProbe:
            httpGet:
              path: /ready
              port: 9000
          livenessProbe:
            httpGet:
              path: /live
              port: 9000
            initialDelaySeconds: 15
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

## Explanation
Values come from cluster objects instead of the manifest itself (no hard-coded secret), probes tell Kubernetes when to route traffic and when to restart, and requests/limits make scheduling predictable.

## Hints
1. Use `valueFrom.configMapKeyRef` and `valueFrom.secretKeyRef` — remove the literal token.
2. Probes use `httpGet: { path, port }`.
3. `resources.requests` and `resources.limits` under the container.

## Tests
```test name="Configuration from the cluster"
@@yaml
spec.template.spec.containers[0].env[0].name == LOG_LEVEL
spec.template.spec.containers[0].env[0].valueFrom.configMapKeyRef.name == worker-config
spec.template.spec.containers[0].env[1].valueFrom.secretKeyRef.key == API_TOKEN
spec.template.spec.containers[0].env[1].value missing
```
```test name="Probes"
@@yaml
spec.template.spec.containers[0].readinessProbe.httpGet.path == /ready
spec.template.spec.containers[0].readinessProbe.httpGet.port == 9000
spec.template.spec.containers[0].livenessProbe.httpGet.path == /live
spec.template.spec.containers[0].livenessProbe.initialDelaySeconds == 15
```
```test name="Resources"
@@yaml
spec.template.spec.containers[0].resources.requests.cpu == 250m
spec.template.spec.containers[0].resources.requests.memory == 256Mi
spec.template.spec.containers[0].resources.limits.memory == 512Mi
```
```test name="No hard-coded secret" hidden
@@nomatch
hard-coded-token
```
