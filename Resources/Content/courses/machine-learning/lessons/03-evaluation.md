## Accuracy can lie

A model that predicts "no disease" for everyone is 99% accurate if 99% of patients are healthy — and completely useless. To evaluate classifiers honestly, count the four possible outcomes for the positive class:

| | Predicted positive | Predicted negative |
|---|---|---|
| **Actually positive** | true positive (TP) | false negative (FN) |
| **Actually negative** | false positive (FP) | true negative (TN) |

This table is the **confusion matrix**. From it:

- **accuracy** = (TP + TN) / all
- **precision** = TP / (TP + FP) — when the model says "positive", how often is it right?
- **recall** = TP / (TP + FN) — of all real positives, how many did it find?
- **F1** = 2 · precision · recall / (precision + recall) — a balance of the two.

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

## Which metric matters?

It depends on the cost of each mistake:

- **Spam filter**: a false positive hides a real email → favour **precision**.
- **Cancer screening**: a false negative misses a disease → favour **recall**.
- Many classifiers output a probability; moving the **decision threshold** (say from 0.5 to 0.3) trades precision for recall.

```quiz id=ml-eval-q1 type=single skill=ml-evaluation
? A fraud detector flags 100 transactions; 80 are really fraud. Overall there were 200 frauds. Precision and recall?
+ precision 0.8, recall 0.4
- precision 0.4, recall 0.8
- precision 0.8, recall 0.8
- precision 0.5, recall 0.4
> TP = 80, FP = 20, FN = 120: 80/100 and 80/200.
```

```quiz id=ml-eval-q2 type=truefalse skill=ml-evaluation
? Lowering a classifier's decision threshold usually increases recall and decreases precision.
= true
> More predictions become positive: fewer misses, more false alarms.
```

```exercise
ml-ex-metrics
```

> [!SUMMARY]
> - Use the confusion matrix (TP, FP, FN, TN), not accuracy alone.
> - Precision: trust in positive predictions. Recall: coverage of real positives. F1 balances them.
> - Choose the metric (and threshold) from the cost of each kind of error.
