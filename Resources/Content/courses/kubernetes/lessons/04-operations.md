## Ingress: HTTP routing into the cluster

An **Ingress** routes external HTTP(S) traffic to Services by host name and path, with TLS. It needs an ingress controller (NGINX, Traefik, cloud load balancers) running in the cluster:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
spec:
  ingressClassName: nginx
  tls:
    - hosts: [shop.example.com]
      secretName: shop-tls
  rules:
    - host: shop.example.com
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
                name: web
                port:
                  number: 80
```

## Autoscaling

A **HorizontalPodAutoscaler** (HPA) adjusts a Deployment's replicas to keep a metric near a target — typically CPU utilisation relative to the pods' CPU **requests**:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

## Rollouts and rollbacks

```bash norun
kubectl set image deployment/api api=ghcr.io/example/api:1.5.0
kubectl rollout status deployment/api       # watch the rolling update
kubectl rollout history deployment/api
kubectl rollout undo deployment/api         # back to the previous version
```

A Deployment's `strategy.rollingUpdate` (`maxSurge`, `maxUnavailable`) controls how many pods are replaced at a time; readiness probes make sure new pods only get traffic once ready.

## Packaging

Real applications have many manifests. **Helm** packages them as charts with templated values (`helm install shop ./chart -f prod-values.yaml`), and **Kustomize** (built into kubectl) layers environment-specific patches over a common base. GitOps tools (Argo CD, Flux) keep the cluster in sync with manifests stored in Git.

```quiz id=k8s-ops-q1 type=single skill=k8s-operations
? An HPA targets 70% CPU utilisation. Pods request 200m CPU and average 280m. What does the HPA do?
+ Add replicas (usage is 140% of the request)
- Remove replicas
- Nothing: 280m is under one CPU
- Raise the CPU limit
> Utilisation is measured against requests: 280/200 = 140% > 70%.
```

```quiz id=k8s-ops-q2 type=truefalse skill=k8s-operations
? An Ingress resource does nothing unless an ingress controller is installed in the cluster.
= true
> The Ingress is just configuration; the controller implements it.
```

```exercise
k8s-ex-ingress-hpa
```

> [!SUMMARY]
> - Ingress routes host/path HTTP traffic (with TLS) to Services via an ingress controller.
> - HPAs scale Deployments on metrics such as CPU relative to requests.
> - Rolling updates replace pods gradually; `rollout undo` reverts; Helm/Kustomize/GitOps manage many manifests.
