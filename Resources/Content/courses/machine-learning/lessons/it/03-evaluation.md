## L'accuratezza può mentire

Un modello che prevede «nessuna malattia» per tutti è accurato al 99% se il 99% dei pazienti è sano — e del tutto inutile. Per valutare onestamente i classificatori, conta i quattro esiti possibili per la classe positiva:

| | Previsto positivo | Previsto negativo |
|---|---|---|
| **Davvero positivo** | vero positivo (TP) | falso negativo (FN) |
| **Davvero negativo** | falso positivo (FP) | vero negativo (TN) |

Questa tabella è la **matrice di confusione**. Da essa:

- **accuratezza** = (TP + TN) / totale
- **precisione** = TP / (TP + FP) — quando il modello dice «positivo», quanto spesso ha ragione?
- **recall** = TP / (TP + FN) — di tutti i veri positivi, quanti ne ha trovati?
- **F1** = 2 · precisione · recall / (precisione + recall) — un equilibrio tra le due.

```python
def confusion(actual, predicted, positive="spam"):
    tp = sum(a == positive and p == positive for a, p in zip(actual, predicted))
    fp = sum(a != positive and p == positive for a, p in zip(actual, predicted))
    fn = sum(a == positive and p != positive for a, p in zip(actual, predicted))
    tn = len(actual) - tp - fp - fn
    return tp, fp, fn, tn

actual    = ["spam", "ham", "spam", "ham", "ham", "spam", "ham", "ham", "spam", "ham"]
predicted = ["spam", "ham", "ham",  "ham", "spam", "spam", "ham", "ham", "ham",  "ham"]
tp, fp, fn, tn = confusion(actual, predicted)
precision = tp / (tp + fp)
recall = tp / (tp + fn)
print(f"TP={tp} FP={fp} FN={fn} TN={tn}")
print(f"accuracy {(tp + tn) / len(actual):.2f}, precision {precision:.2f}, recall {recall:.2f}, F1 {2 * precision * recall / (precision + recall):.2f}")
```

## Quale metrica conta?

Dipende dal costo di ogni errore:

- **Filtro antispam**: un falso positivo nasconde un'email vera → favorisci la **precisione**.
- **Screening oncologico**: un falso negativo non vede una malattia → favorisci il **recall**.
- Molti classificatori restituiscono una probabilità; spostare la **soglia di decisione** (per esempio da 0.5 a 0.3) scambia precisione con recall.

```quiz id=ml-eval-q1 type=single skill=ml-evaluation
? Un rilevatore di frodi segnala 100 transazioni; 80 sono davvero frodi. In tutto le frodi erano 200. Precisione e recall?
+ precisione 0.8, recall 0.4
- precisione 0.4, recall 0.8
- precisione 0.8, recall 0.8
- precisione 0.5, recall 0.4
> TP = 80, FP = 20, FN = 120: 80/100 e 80/200.
```

```quiz id=ml-eval-q2 type=truefalse skill=ml-evaluation
? Abbassare la soglia di decisione di un classificatore di solito aumenta il recall e diminuisce la precisione.
= true
> Più previsioni diventano positive: meno casi mancati, più falsi allarmi.
```

```exercise
ml-ex-metrics
```

> [!SUMMARY]
> - Usa la matrice di confusione (TP, FP, FN, TN), non solo l'accuratezza.
> - Precisione: fiducia nelle previsioni positive. Recall: copertura dei veri positivi. F1 le bilancia.
> - Scegli la metrica (e la soglia) in base al costo di ogni tipo di errore.
