## Configuration out of the image

The same image should run in development, staging and production; only the configuration changes. Kubernetes provides **ConfigMaps** for ordinary settings and **Secrets** for sensitive values, injected as environment variables or files:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: api-config
data:
  LOG_LEVEL: info
  FEATURE_SEARCH: "true"
---
apiVersion: v1
kind: Secret
metadata:
  name: api-secrets
type: Opaque
stringData:
  DATABASE_URL: postgresql://api:change-me@db:5432/api
```

```yaml
# inside the Deployment's container spec
env:
  - name: LOG_LEVEL
    valueFrom:
      configMapKeyRef:
        name: api-config
        key: LOG_LEVEL
  - name: DATABASE_URL
    valueFrom:
      secretKeyRef:
        name: api-secrets
        key: DATABASE_URL
envFrom:
  - configMapRef:
      name: api-config
```

> [!WARNING] Secrets are only encoded
> Secret values are base64-encoded, not encrypted, by default. Restrict who can read them (RBAC), enable encryption at rest, and keep real secrets out of Git (use sealed secrets or an external secret manager).

## Health probes

Kubernetes needs to know whether a container is healthy:

- **readinessProbe**: may this pod receive traffic *now*? Failing removes it from Service endpoints (e.g. while warming up).
- **livenessProbe**: is it stuck? Failing restarts the container.
- **startupProbe**: give slow starters time before liveness kicks in.

## Requests and limits

**Requests** reserve CPU and memory for scheduling; **limits** cap usage (exceeding the memory limit kills the container with OOMKilled; CPU is throttled):

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
        - name: api
          image: ghcr.io/example/api:1.4.0
          ports:
            - containerPort: 8000
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8000
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8000
            initialDelaySeconds: 10
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
```

`100m` is 0.1 CPU; `Mi` are mebibytes.

```quiz id=k8s-config-q1 type=single skill=k8s-config
? A pod fails its readiness probe but passes liveness. What happens?
+ It stays running but receives no Service traffic until it becomes ready
- It is restarted immediately
- The node is drained
- Nothing at all
> Readiness controls traffic; liveness controls restarts.
```

```quiz id=k8s-config-q2 type=single skill=k8s-config
? A container keeps being killed with reason OOMKilled. What is the likely cause?
+ It exceeds its memory limit
- Its CPU request is too high
- The readiness probe path is wrong
- The image tag is missing
> Exceeding the memory limit terminates the container.
```

```exercise
k8s-ex-probes
```

> [!SUMMARY]
> - ConfigMaps (settings) and Secrets (sensitive values) inject configuration via env or files.
> - Readiness gates traffic, liveness restarts stuck containers, startup protects slow boots.
> - Requests drive scheduling; limits cap usage (memory overruns are OOMKilled).
