## Deployment

Un **Deployment** descrive un modello per i pod e quante repliche mantenere. Il suo `selector` gli dice quali pod possiede — devono corrispondere alle etichette del modello:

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

Cambia il tag dell'immagine e applica di nuovo: il Deployment esegue un **rolling update**, sostituendo i pod pochi alla volta così il servizio non va mai giù.

## Etichette e selettori

Le **etichette** (label) sono tag chiave/valore sugli oggetti (`app: api`, `tier: backend`, `env: prod`). I **selettori** le interrogano. Questo accoppiamento debole è ovunque: i Deployment selezionano i loro pod, i Service selezionano i pod a cui inviare il traffico, `kubectl get pods -l app=api` filtra per etichetta.

## Service

I pod vanno e vengono, e i loro IP cambiano. Un **Service** fornisce un IP virtuale e un nome DNS stabili (`api.default.svc.cluster.local`, o solo `api` dentro il namespace) e bilancia il carico tra i pod pronti che il suo selettore trova. Più documenti possono stare in un solo file, separati da `---`:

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

| Tipo | Raggiungibile da |
|------|---------------|
| `ClusterIP` (predefinito) | solo dall'interno del cluster |
| `NodePort` | l'IP di ogni nodo su una porta alta |
| `LoadBalancer` | un load balancer esterno (provider cloud) |

`port` è quella a cui si collegano i client; `targetPort` è la porta del container a cui viene inoltrato il traffico.

```quiz id=k8s-wl-q1 type=single skill=k8s-workloads
? Un Service ha `selector: {app: shop}` ma i pod hanno l'etichetta `app: store`. Che cosa succede?
+ Il Service non ha endpoint, quindi le richieste verso di esso falliscono
- Kubernetes rinomina le etichette dei pod
- Il Service seleziona ogni pod del namespace
- Il Deployment si rifiuta di partire
> I selettori devono corrispondere esattamente alle etichette.
```

```quiz id=k8s-wl-q2 type=single skill=k8s-workloads
? I client chiamano `http://api` sulla porta 80; il container ascolta sulla 8000. Quali porte del Service sono corrette?
+ `port: 80, targetPort: 8000`
- `port: 8000, targetPort: 80`
- `port: 80, targetPort: 80`
- `nodePort: 8000`
> port = quella che usano i client; targetPort = dove ascolta il container.
```

```exercise
k8s-ex-service
```

> [!SUMMARY]
> - I Deployment mantengono N repliche di un modello di pod e distribuiscono le modifiche gradualmente.
> - Le etichette marcano gli oggetti; i selettori collegano Deployment e Service ai pod.
> - I Service danno ai pod un nome stabile e bilanciano il carico; ClusterIP, NodePort, LoadBalancer.
