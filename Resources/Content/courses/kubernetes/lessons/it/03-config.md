## La configurazione fuori dall'immagine

La stessa immagine dovrebbe girare in sviluppo, staging e produzione; cambia solo la configurazione. Kubernetes fornisce le **ConfigMap** per le impostazioni ordinarie e i **Secret** per i valori sensibili, iniettati come variabili d'ambiente o file:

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

> [!WARNING] I Secret sono solo codificati
> Per default i valori dei Secret sono codificati in base64, non cifrati. Limita chi può leggerli (RBAC), attiva la cifratura a riposo e tieni i segreti veri fuori da Git (usa i sealed secret o un gestore di segreti esterno).

## Probe di salute

Kubernetes ha bisogno di sapere se un container è sano:

- **readinessProbe**: questo pod può ricevere traffico *adesso*? Se fallisce viene tolto dagli endpoint del Service (per esempio mentre si scalda).
- **livenessProbe**: è bloccato? Se fallisce il container viene riavviato.
- **startupProbe**: dà tempo a chi parte lentamente prima che entri in gioco la liveness.

## Request e limit

Le **request** riservano CPU e memoria per la pianificazione; i **limit** ne limitano l'uso (superare il limite di memoria uccide il container con OOMKilled; la CPU viene rallentata):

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

`100m` è 0,1 CPU; `Mi` sono mebibyte.

```quiz id=k8s-config-q1 type=single skill=k8s-config
? Un pod fallisce la readiness probe ma supera la liveness. Che cosa succede?
+ Resta in esecuzione ma non riceve traffico dal Service finché non diventa pronto
- Viene riavviato subito
- Il nodo viene svuotato
- Assolutamente niente
> La readiness controlla il traffico; la liveness controlla i riavvii.
```

```quiz id=k8s-config-q2 type=single skill=k8s-config
? Un container continua a essere ucciso con il motivo OOMKilled. Qual è la causa probabile?
+ Supera il suo limite di memoria
- La sua request di CPU è troppo alta
- Il percorso della readiness probe è sbagliato
- Manca il tag dell'immagine
> Superare il limite di memoria termina il container.
```

```exercise
k8s-ex-probes
```

> [!SUMMARY]
> - Le ConfigMap (impostazioni) e i Secret (valori sensibili) iniettano la configurazione tramite ambiente o file.
> - La readiness regola il traffico, la liveness riavvia i container bloccati, la startup protegge gli avvii lenti.
> - Le request guidano la pianificazione; i limit limitano l'uso (chi sfora la memoria viene OOMKilled).
