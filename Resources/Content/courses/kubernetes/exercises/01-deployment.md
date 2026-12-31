---
id: k8s-ex-deployment
title: A Deployment manifest
kind: write
difficulty: beginner
runtime: config
lesson: k8s-basics
skills: k8s-basics, k8s-workloads
---
## Description
Write `deployment.yaml`: a Deployment named `web` with **3** replicas of a pod labelled `app: web`, running one container `nginx` from `nginx:1.27` that listens on port `80`. The selector must match the pod template's labels.

## Objective
Write a valid Deployment with matching selector and labels.

## Starter
```yaml file=deployment.yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    - name: nginx
      image: nginx
```

## Solution
```yaml file=deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: nginx
          image: nginx:1.27
          ports:
            - containerPort: 80
```

## Explanation
Deployments live in the `apps/v1` API group. The selector (`matchLabels: app: web`) must match the template's labels, otherwise the API server rejects the manifest.

## Hints
1. `apiVersion: apps/v1`, `kind: Deployment`.
2. `spec.selector.matchLabels` and `spec.template.metadata.labels` both `app: web`.
3. The container goes under `spec.template.spec.containers`.

## Tests
```test name="Kind and replicas"
@@yaml
apiVersion == apps/v1
kind == Deployment
metadata.name == web
spec.replicas == 3
```
```test name="Selector matches the template"
@@yaml
spec.selector.matchLabels.app == web
spec.template.metadata.labels.app == web
```
```test name="Container"
@@yaml
spec.template.spec.containers count 1
spec.template.spec.containers[0].image == nginx:1.27
spec.template.spec.containers[0].ports[0].containerPort == 80
```
