## Ingress: instradamento HTTP verso il cluster

Un **Ingress** instrada il traffico HTTP(S) esterno verso i Service in base a nome host e percorso, con TLS. Richiede un ingress controller (NGINX, Traefik, load balancer del cloud) in esecuzione nel cluster:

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

Un **HorizontalPodAutoscaler** (HPA) regola le repliche di un Deployment per mantenere una metrica vicina a un obiettivo — tipicamente l'utilizzo della CPU rispetto alle **request** di CPU dei pod:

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

## Rollout e rollback

```bash norun
kubectl set image deployment/api api=ghcr.io/example/api:1.5.0
kubectl rollout status deployment/api       # watch the rolling update
kubectl rollout history deployment/api
kubectl rollout undo deployment/api         # back to the previous version
```

Lo `strategy.rollingUpdate` di un Deployment (`maxSurge`, `maxUnavailable`) controlla quanti pod vengono sostituiti alla volta; le readiness probe assicurano che i nuovi pod ricevano traffico solo quando sono pronti.

## Impacchettamento

Le applicazioni reali hanno molti manifest. **Helm** li impacchetta come chart con valori basati su template (`helm install shop ./chart -f prod-values.yaml`), e **Kustomize** (integrato in kubectl) sovrappone patch specifiche per ambiente a una base comune. Gli strumenti GitOps (Argo CD, Flux) mantengono il cluster sincronizzato con i manifest conservati in Git.

```quiz id=k8s-ops-q1 type=single skill=k8s-operations
? Un HPA punta al 70% di utilizzo della CPU. I pod richiedono 200m di CPU e ne usano in media 280m. Che cosa fa l'HPA?
+ Aggiunge repliche (l'uso è il 140% della request)
- Toglie repliche
- Niente: 280m è sotto una CPU
- Alza il limit di CPU
> L'utilizzo si misura rispetto alle request: 280/200 = 140% > 70%.
```

```quiz id=k8s-ops-q2 type=truefalse skill=k8s-operations
? Una risorsa Ingress non fa nulla se nel cluster non è installato un ingress controller.
= true
> L'Ingress è solo configurazione; è il controller a implementarlo.
```

```exercise
k8s-ex-ingress-hpa
```

> [!SUMMARY]
> - L'Ingress instrada il traffico HTTP per host/percorso (con TLS) verso i Service tramite un ingress controller.
> - Gli HPA scalano i Deployment in base a metriche come la CPU rispetto alle request.
> - I rolling update sostituiscono i pod gradualmente; `rollout undo` torna indietro; Helm/Kustomize/GitOps gestiscono molti manifest.
