## Declare what you want

Docker runs containers on one machine. **Kubernetes** (k8s) runs them across a **cluster** of machines and keeps them running: you declare the **desired state** ("3 replicas of the API, version 1.4"), and controllers continuously compare it with the actual state and fix differences — rescheduling pods when a node dies, restarting crashed containers, rolling out new versions.

## The building blocks

| Object | Role |
|--------|------|
| **Node** | a machine (VM or physical) that runs pods |
| **Pod** | one or more containers sharing an IP and volumes — the unit of scheduling |
| **Deployment** | keeps N identical pods running and manages updates |
| **Service** | a stable name and IP that load-balances across pods |
| **ConfigMap / Secret** | configuration and sensitive values for pods |
| **Namespace** | a virtual cluster inside the cluster, for grouping and isolation |

The **control plane** (API server, scheduler, controllers, etcd) stores the desired state and makes decisions; **kubelets** on the nodes start the containers.

## Everything is a manifest

Objects are written as YAML **manifests** with four top-level fields: `apiVersion`, `kind`, `metadata` and `spec`. A bare pod looks like this (in practice you let a Deployment create pods):

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: hello
  labels:
    app: hello
spec:
  containers:
    - name: web
      image: nginx:1.27
      ports:
        - containerPort: 80
```

Press **Try it**: the checker parses the manifest and reports indentation problems with their line numbers — the most common Kubernetes mistake.

## kubectl

```bash norun
kubectl apply -f hello.yaml          # create or update from a manifest (declarative)
kubectl get pods -o wide             # list pods, with node and IP
kubectl describe pod hello           # details and recent events (why is it Pending?)
kubectl logs hello -f                # container logs
kubectl exec -it hello -- sh         # a shell inside the container
kubectl delete -f hello.yaml
```

For a local cluster use **kind**, **minikube** or **k3d** (all run Kubernetes inside Docker), or Docker Desktop/OrbStack's built-in Kubernetes. They need Docker and the internet to download images, so run them in your own terminal.

```quiz id=k8s-basics-q1 type=single skill=k8s-basics
? A node crashes. What happens to the pods of a Deployment that were running on it?
+ The Deployment's controller creates replacement pods on other nodes
- They are lost until someone runs kubectl apply again
- The whole Deployment is deleted
- Kubernetes waits for the node to come back
> Controllers reconcile actual state with desired state automatically.
```

```quiz id=k8s-basics-q2 type=multiple skill=k8s-basics
? Which top-level fields does every manifest have?
+ apiVersion
+ kind
+ metadata
- containers
> Most objects also have `spec`; `containers` lives inside a pod spec.
```

```exercise
k8s-ex-deployment
```

> [!SUMMARY]
> - Kubernetes reconciles declared desired state with reality across a cluster.
> - Pods run containers; Deployments manage pods; Services give them a stable address.
> - Manifests (apiVersion, kind, metadata, spec) are applied with `kubectl apply`.
