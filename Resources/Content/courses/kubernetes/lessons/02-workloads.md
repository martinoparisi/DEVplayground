## Deployments

A **Deployment** describes a template for pods and how many replicas to keep. Its `selector` tells it which pods it owns — they must match the labels in the template:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  labels:
    app: api
spec:
  replicas: 3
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
```

Change the image tag and re-apply: the Deployment performs a **rolling update**, replacing pods a few at a time so the service never goes down.

## Labels and selectors

**Labels** are key/value tags on objects (`app: api`, `tier: backend`, `env: prod`). **Selectors** query them. This loose coupling is everywhere: Deployments select their pods, Services select the pods to send traffic to, `kubectl get pods -l app=api` filters by label.

## Services

Pods come and go, and their IPs change. A **Service** provides a stable virtual IP and DNS name (`api.default.svc.cluster.local`, or just `api` inside the namespace) and load-balances across the ready pods its selector matches. Multiple documents can live in one file, separated by `---`:

```yaml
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
---
apiVersion: v1
kind: Service
metadata:
  name: api-public
spec:
  type: LoadBalancer
  selector:
    app: api
  ports:
    - port: 443
      targetPort: 8000
```

| Type | Reachable from |
|------|---------------|
| `ClusterIP` (default) | inside the cluster only |
| `NodePort` | every node's IP on a high port |
| `LoadBalancer` | an external load balancer (cloud providers) |

`port` is what clients connect to; `targetPort` is the container port traffic is forwarded to.

```quiz id=k8s-wl-q1 type=single skill=k8s-workloads
? A Service has `selector: {app: shop}` but the pods are labelled `app: store`. What happens?
+ The Service has no endpoints, so requests to it fail
- Kubernetes renames the pod labels
- The Service selects every pod in the namespace
- The Deployment refuses to start
> Selectors must match labels exactly.
```

```quiz id=k8s-wl-q2 type=single skill=k8s-workloads
? Clients call `http://api` on port 80; the container listens on 8000. Which Service ports are correct?
+ `port: 80, targetPort: 8000`
- `port: 8000, targetPort: 80`
- `port: 80, targetPort: 80`
- `nodePort: 8000`
> port = what clients use; targetPort = where the container listens.
```

```exercise
k8s-ex-service
```

> [!SUMMARY]
> - Deployments keep N replicas of a pod template and roll out changes gradually.
> - Labels tag objects; selectors connect Deployments and Services to pods.
> - Services give pods a stable name and load-balance; ClusterIP, NodePort, LoadBalancer.
