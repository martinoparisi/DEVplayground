## Dichiara ciò che vuoi

Docker esegue container su una sola macchina. **Kubernetes** (k8s) li esegue su un **cluster** di macchine e li mantiene in funzione: dichiari lo **stato desiderato** («3 repliche dell'API, versione 1.4»), e dei controller confrontano continuamente con lo stato effettivo e correggono le differenze — ripianificando i pod quando un nodo muore, riavviando i container andati in crash, distribuendo le nuove versioni.

## I mattoni

| Oggetto | Ruolo |
|--------|------|
| **Node** | una macchina (VM o fisica) che esegue i pod |
| **Pod** | uno o più container che condividono un IP e i volumi — l'unità di pianificazione |
| **Deployment** | mantiene in esecuzione N pod identici e gestisce gli aggiornamenti |
| **Service** | un nome e un IP stabili che bilanciano il carico tra i pod |
| **ConfigMap / Secret** | configurazione e valori sensibili per i pod |
| **Namespace** | un cluster virtuale dentro il cluster, per raggruppare e isolare |

Il **control plane** (API server, scheduler, controller, etcd) memorizza lo stato desiderato e prende le decisioni; i **kubelet** sui nodi avviano i container.

## Tutto è un manifest

Gli oggetti si scrivono come **manifest** YAML con quattro campi principali: `apiVersion`, `kind`, `metadata` e `spec`. Un pod isolato appare così (in pratica lasci che sia un Deployment a creare i pod):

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

Premi **Provalo**: il verificatore analizza il manifest e segnala i problemi di indentazione con i numeri di riga — l'errore più comune in Kubernetes.

## kubectl

```bash norun
kubectl apply -f hello.yaml          # create or update from a manifest (declarative)
kubectl get pods -o wide             # list pods, with node and IP
kubectl describe pod hello           # details and recent events (why is it Pending?)
kubectl logs hello -f                # container logs
kubectl exec -it hello -- sh         # a shell inside the container
kubectl delete -f hello.yaml
```

Per un cluster locale usa **kind**, **minikube** o **k3d** (tutti eseguono Kubernetes dentro Docker), oppure il Kubernetes integrato di Docker Desktop/OrbStack. Richiedono Docker e internet per scaricare le immagini, quindi eseguili nel tuo terminale.

```quiz id=k8s-basics-q1 type=single skill=k8s-basics
? Un nodo va in crash. Che fine fanno i pod di un Deployment che giravano su di esso?
+ Il controller del Deployment crea pod sostitutivi su altri nodi
- Sono persi finché qualcuno non esegue di nuovo kubectl apply
- L'intero Deployment viene cancellato
- Kubernetes aspetta che il nodo torni
> I controller riconciliano automaticamente lo stato effettivo con quello desiderato.
```

```quiz id=k8s-basics-q2 type=multiple skill=k8s-basics
? Quali campi principali ha ogni manifest?
+ apiVersion
+ kind
+ metadata
- containers
> La maggior parte degli oggetti ha anche `spec`; `containers` sta dentro la spec di un pod.
```

```exercise
k8s-ex-deployment
```

> [!SUMMARY]
> - Kubernetes riconcilia lo stato desiderato dichiarato con la realtà su un cluster.
> - I pod eseguono i container; i Deployment gestiscono i pod; i Service danno loro un indirizzo stabile.
> - I manifest (apiVersion, kind, metadata, spec) si applicano con `kubectl apply`.
