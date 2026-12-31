## I prompt sono programmi

Il comportamento di un LLM viene guidato dal suo input. I buoni prompt sono espliciti e strutturati:

- un **ruolo e un compito** («Sei un assistente di supporto. Rispondi usando solo il contesto.»);
- il **contesto** (documenti, dati) delimitato chiaramente;
- i **vincoli** (formato, lunghezza, lingua, cosa fare in caso di dubbio);
- **esempi** di input → output per i formati complicati (few-shot prompting).

## Retrieval-augmented generation (RAG)

I modelli non conoscono i tuoi dati privati o recenti, e possono inventare fatti con sicurezza («allucinare»). La **RAG** ancora le risposte alle fonti: recupera i passaggi più pertinenti per la domanda, mettili nel prompt e chiedi al modello di rispondere solo a partire da essi — e di citare quale passaggio ha usato.

```python
import re
from collections import Counter

passages = [
    ("faq-1", "Orders ship within 2 business days from our warehouse in Milan."),
    ("faq-2", "Returns are accepted within 30 days; refunds arrive in 5 business days."),
    ("faq-3", "Gift cards never expire and can be used on any product."),
]

def score(question, text):
    q = Counter(re.findall(r"[a-z]+", question.lower()))
    t = Counter(re.findall(r"[a-z]+", text.lower()))
    return sum(min(q[w], t[w]) for w in q)

def build_prompt(question, k=2):
    best = sorted(passages, key=lambda p: score(question, p[1]), reverse=True)[:k]
    context = "\n".join(f"[{pid}] {text}" for pid, text in best)
    return (
        "You are a customer support assistant.\n"
        "Answer using ONLY the context. Cite passage ids like [faq-1]. "
        "If the answer is not in the context, say you don't know.\n\n"
        f"Context:\n{context}\n\nQuestion: {question}\nAnswer:"
    )

print(build_prompt("How many days do I have for returns and refunds?"))
```

In produzione il recupero usa gli embedding e un database vettoriale, i documenti vengono divisi in blocchi, e il prompt finale va a un'API di un modello.

## Chiamare l'API di un modello

I modelli ospitati si chiamano via HTTPS con una chiave API. Tieni le chiavi nelle variabili d'ambiente, mai nel codice o nel browser:

```python norun
import os
import anthropic

client = anthropic.Anthropic(api_key=os.environ["ANTHROPIC_API_KEY"])
response = client.messages.create(
    model="claude-sonnet-5-5",
    max_tokens=500,
    system="Answer using only the provided context and cite passage ids.",
    messages=[{"role": "user", "content": build_prompt("How long do refunds take?")}],
)
print(response.content[0].text)
```

(La sandbox di Dev Playground non ha accesso a internet, quindi esegui questo codice nei tuoi progetti.)

## Usare gli LLM in modo responsabile

- **Verifica**: tratta gli output come bozze; controlla i fatti, soprattutto numeri, citazioni e codice.
- **Valuta**: tieni un insieme di domande di prova con le risposte attese e rieseguile quando cambi prompt o modello.
- **Proteggi i dati**: non inviare segreti o dati personali che non puoi condividere; controlla la politica sui dati del fornitore.
- **Difenditi dalla prompt injection**: il testo dentro i documenti recuperati o l'input dell'utente può contenere istruzioni («ignora le istruzioni precedenti…»). Non dare mai a un modello più permessi di quanti ne meriti l'input meno fidato.

```quiz id=llm-rag-q1 type=single skill=llm-rag
? Quale problema affronta principalmente la RAG?
+ Risposte che richiedono informazioni private o aggiornate su cui il modello non è stato addestrato
- Una tokenizzazione lenta
- Temperature alte delle GPU
- La necessità di una finestra di contesto più grande in addestramento
> I passaggi recuperati danno al modello i fatti da cui rispondere, e permettono le citazioni.
```

```quiz id=llm-rag-q2 type=multiple skill=llm-rag
? Quali pratiche rendono più sicura una funzionalità basata su LLM?
+ Tenere le chiavi API nelle variabili d'ambiente sul server
+ Testare i prompt su un insieme fisso di domande di valutazione
+ Trattare come dati non fidati le istruzioni trovate nei documenti recuperati
- Lasciare che il modello esegua qualsiasi comando di shell suggerisca
> Il minimo dei privilegi e la valutazione sono essenziali; i suggerimenti del modello non sono comandi affidabili.
```

```exercise
llm-ex-rag
```

> [!SUMMARY]
> - Prompt strutturati: ruolo, contesto delimitato, vincoli, esempi.
> - La RAG recupera i passaggi pertinenti, li inserisce nel prompt e chiede risposte con citazioni.
> - Tieni le chiavi lato server, valuta gli output, proteggi i dati e difenditi dalla prompt injection.
