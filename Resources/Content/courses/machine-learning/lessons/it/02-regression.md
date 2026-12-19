## Un modello con dei parametri

La regressione lineare prevede un numero come somma pesata: `ŷ = w·x + b`. Addestrare significa trovare i `w` e `b` che rendono le previsioni più vicine ai valori veri. «Più vicine» viene definito da una **funzione di perdita** (loss), tipicamente l'**errore quadratico medio**:

`MSE = mean((ŷ - y)²)`

## Discesa del gradiente

La loss è una funzione dei parametri. Il suo **gradiente** (le derivate parziali) punta nella direzione in cui la loss cresce più in fretta, quindi facciamo piccoli passi nella direzione opposta:

```
w ← w − learning_rate · ∂MSE/∂w      with ∂MSE/∂w = 2·mean((ŷ − y)·x)
b ← b − learning_rate · ∂MSE/∂b      with ∂MSE/∂b = 2·mean(ŷ − y)
```

Ripeti finché la loss non smette di migliorare. Questa sola idea — calcolare una loss, seguirne il gradiente in discesa — addestra tutto, dai modelli lineari alle grandi reti neurali.

```python
# House size (m²) → price (k€). True relation used to generate the data: price = 3·size + 20 (+ noise)
sizes = [50, 60, 75, 80, 95, 110, 120]
prices = [172, 199, 248, 262, 301, 352, 378]

xs = [s / 100 for s in sizes]           # scale the feature so a single learning rate works
w, b, lr = 0.0, 0.0, 0.5

def mse(w, b):
    return sum((w * x + b - y) ** 2 for x, y in zip(xs, prices)) / len(xs)

for step in range(2001):
    errors = [w * x + b - y for x, y in zip(xs, prices)]
    grad_w = 2 * sum(e * x for e, x in zip(errors, xs)) / len(xs)
    grad_b = 2 * sum(errors) / len(xs)
    w -= lr * grad_w
    b -= lr * grad_b
    if step in (0, 10, 100, 2000):
        print(f"step {step:4d}  loss {mse(w, b):10.2f}")

print(f"price ≈ {w / 100:.2f} · size + {b:.1f}")
print(f"prediction for 100 m²: {w * 1.0 + b:.0f} k€")
```

## Il learning rate

- Troppo piccolo: l'addestramento procede a passo di lumaca.
- Troppo grande: i passi superano il minimo e la loss **esplode**.

Scalare le feature (qui le dimensioni divise per 100) permette a un solo learning rate di andare bene per tutti i parametri. Con NumPy lo stesso algoritmo sono poche righe vettorizzate, e le librerie offrono anche una soluzione in forma chiusa per la regressione lineare (minimi quadrati) — ma è la discesa del gradiente a generalizzarsi ai modelli con milioni di parametri.

```quiz id=ml-reg-q1 type=single skill=ml-regression
? Durante l'addestramento la loss cresce a ogni passo e diventa `inf`. Qual è la causa più probabile?
+ Il learning rate è troppo grande
- Il learning rate è troppo piccolo
- Ci sono troppi dati di addestramento
- Il modello ha troppo pochi parametri
> Superare il minimo fa divergere gli aggiornamenti.
```

```quiz id=ml-reg-q2 type=single skill=ml-regression
? Per l'MSE con ŷ = w·x + b, quanto vale ∂MSE/∂b?
+ 2·mean(ŷ − y)
- 2·mean((ŷ − y)·x)
- mean(y)
- 0
> Il coefficiente di b è 1, quindi la derivata è il doppio dell'errore medio.
```

```exercise
ml-ex-gradient-descent
```

> [!SUMMARY]
> - Un modello ha dei parametri; una loss (per esempio l'MSE) ne misura l'errore.
> - La discesa del gradiente aggiorna i parametri contro il gradiente, scalato dal learning rate.
> - Scala le feature; osserva la loss per regolare il learning rate.
