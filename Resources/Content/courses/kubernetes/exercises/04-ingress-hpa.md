---
id: k8s-ex-ingress-hpa
title: Ingress and autoscaling
kind: write
difficulty: advanced
runtime: config
lesson: k8s-operations
skills: k8s-operations
---
## Description
Write two documents:

1. an Ingress `store` (class `nginx`) for host `store.example.com` with TLS from Secret `store-tls`, routing path `/api` (Prefix) to Service `api` port `80` and `/` (Prefix) to Service `frontend` port `80`;
2. a HorizontalPodAutoscaler `api` (`autoscaling/v2`) scaling Deployment `api` between `3` and `12` replicas at `60`% average CPU utilisation.

## Objective
Expose services over HTTP and scale them automatically.

## Starter
```yaml file=store.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: store
```

## Solution
```yaml file=store.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: store
spec:
  ingressClassName: nginx
  tls:
    - hosts: [store.example.com]
      secretName: store-tls
  rules:
    - host: store.example.com
      http:
        paths:
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: api
                port:
                  number: 80
          - path: /
            pathType: Prefix
            backend:
              service:
                name: frontend
                port:
                  number: 80
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

## Explanation
The Ingress maps one host to two Services by path prefix (the more specific `/api` is listed first), with TLS terminated using the certificate in `store-tls`. The HPA keeps the API's average CPU near 60% of its requests within 3–12 replicas.

## Hints
1. Ingress backends use `service: { name, port: { number } }`.
2. TLS: `tls: - hosts: [store.example.com] secretName: store-tls`.
3. HPA: `scaleTargetRef`, `minReplicas`, `maxReplicas`, and a `Resource` metric with `averageUtilization`.

## Tests
```test name="Ingress routing"
@@yaml
doc[0] kind == Ingress
doc[0] spec.ingressClassName == nginx
doc[0] spec.tls[0].secretName == store-tls
doc[0] spec.rules[0].host == store.example.com
doc[0] spec.rules[0].http.paths[0].path == /api
doc[0] spec.rules[0].http.paths[0].backend.service.name == api
doc[0] spec.rules[0].http.paths[1].backend.service.name == frontend
doc[0] spec.rules[0].http.paths[1].backend.service.port.number == 80
```
```test name="Autoscaler"
@@yaml
doc[1] kind == HorizontalPodAutoscaler
doc[1] spec.scaleTargetRef.name == api
doc[1] spec.minReplicas == 3
doc[1] spec.maxReplicas == 12
doc[1] spec.metrics[0].resource.target.averageUtilization == 60
```
