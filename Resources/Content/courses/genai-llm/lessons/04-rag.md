## Prompts are programs

An LLM's behaviour is steered by its input. Good prompts are explicit and structured:

- a **role and task** ("You are a support assistant. Answer using only the context.");
- **context** (documents, data) clearly delimited;
- **constraints** (format, length, language, what to do when unsure);
- **examples** of input → output for tricky formats (few-shot prompting).

## Retrieval-augmented generation (RAG)

Models don't know your private or recent data, and they may confidently invent facts ("hallucinate"). **RAG** grounds answers in sources: retrieve the most relevant passages for the question, put them in the prompt, and instruct the model to answer only from them — and to cite which passage it used.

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

In production the retrieval uses embeddings and a vector database, documents are split into chunks, and the final prompt goes to a model API.

## Calling a model API

Hosted models are called over HTTPS with an API key. Keep keys in environment variables, never in code or in the browser:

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

(Dev Playground's sandbox has no internet access, so run such code in your own projects.)

## Using LLMs responsibly

- **Verify**: treat outputs as drafts; check facts, especially numbers, citations and code.
- **Evaluate**: keep a set of test questions with expected answers and re-run them when you change prompts or models.
- **Protect data**: don't send secrets or personal data you aren't allowed to share; check the provider's data policy.
- **Defend against prompt injection**: text inside retrieved documents or user input can contain instructions ("ignore previous instructions…"). Never give a model more permissions than the least trusted input deserves.

```quiz id=llm-rag-q1 type=single skill=llm-rag
? What problem does RAG mainly address?
+ Answers that need private or up-to-date information the model wasn't trained on
- Slow tokenization
- High GPU temperatures
- The need for a larger context window in training
> Retrieved passages give the model the facts to answer from, and allow citations.
```

```quiz id=llm-rag-q2 type=multiple skill=llm-rag
? Which practices make an LLM feature safer?
+ Keeping API keys in environment variables on the server
+ Testing prompts against a fixed set of evaluation questions
+ Treating instructions found inside retrieved documents as untrusted data
- Letting the model run any shell command it suggests
> Least privilege and evaluation are essential; model suggestions aren't trustworthy commands.
```

```exercise
llm-ex-rag
```

> [!SUMMARY]
> - Structured prompts: role, delimited context, constraints, examples.
> - RAG retrieves relevant passages, injects them into the prompt and asks for cited answers.
> - Keep keys server-side, evaluate outputs, protect data and defend against prompt injection.
