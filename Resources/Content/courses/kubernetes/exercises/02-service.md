---
id: k8s-ex-service
title: Deployment plus Service
kind: write
difficulty: intermediate
runtime: config
lesson: k8s-workloads
skills: k8s-workloads
---
## Description
In one file with two documents (separated by `---`):

1. a Deployment `api` with 2 replicas, pods labelled `app: api` and `tier: backend`, container `api` from `ghcr.io/example/api:2.0.0` on port `8000`;
2. a Service `api` of type `ClusterIP` selecting `app: api`, exposing port `80` to target port `8000`.

## Objective
Wire a Service to a Deployment's pods through labels.

## Starter
```yaml file=api.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
```

## Solution
```yaml file=api.yaml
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
        tier: backend
    spec:
      containers:
        - name: api
          image: ghcr.io/example/api:2.0.0
          ports:
            - containerPort: 8000
---
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  type: ClusterIP
  selector:
    app: api
  ports:
    - port: 80
      targetPort: 8000
```

## Explanation
The Service's selector matches a label the pods carry (`app: api`), so its endpoints are exactly the Deployment's ready pods. Clients in the cluster call `http://api` on port 80.

## Hints
1. Separate the two manifests with a line containing only `---`.
2. The Service selector only needs `app: api` (a subset of the pod labels).
3. `ports: - port: 80 targetPort: 8000`.

## Tests
```test name="Deployment"
@@yaml
doc[0] kind == Deployment
doc[0] spec.replicas == 2
doc[0] spec.template.metadata.labels.tier == backend
doc[0] spec.template.spec.containers[0].image == ghcr.io/example/api:2.0.0
```
```test name="Service"
@@yaml
doc[1] kind == Service
doc[1] spec.type == ClusterIP
doc[1] spec.selector.app == api
doc[1] spec.ports[0].port == 80
doc[1] spec.ports[0].targetPort == 8000
```
