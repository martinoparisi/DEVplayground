---
id: llm-ex-rag
title: Build a RAG prompt
kind: write
difficulty: intermediate
runtime: python
lesson: llm-rag
skills: llm-rag
---
## Description
Write `build_prompt(question, passages, k=2)`:

1. score each passage `(id, text)` by the number of **distinct** lower-case words (letters only) it shares with the question, ignoring the stop words `{"the", "a", "an", "is", "are", "do", "i", "how", "what", "to", "of", "for", "in", "my"}`;
2. keep the `k` best passages with score > 0 (ties: original order);
3. return the prompt:

```text
Answer using only the context and cite passage ids.
Context:
[faq-2] Returns are accepted within 30 days.
Question: How long do I have for returns?
```

If no passage scores above 0, the context line is `(no relevant passages)` and the instruction line is replaced by `Say that you don't know.`

## Objective
Implement the retrieval and prompt-assembly steps of RAG.

## Starter
```python
def build_prompt(question, passages, k=2):
    return "Question: " + question
```

## Solution
```python
import re

STOP = {"the", "a", "an", "is", "are", "do", "i", "how", "what", "to", "of", "for", "in", "my"}

def words(text):
    return set(re.findall(r"[a-z]+", text.lower())) - STOP

def build_prompt(question, passages, k=2):
    q = words(question)
    scored = [(len(q & words(text)), index, pid, text) for index, (pid, text) in enumerate(passages)]
    best = sorted((s for s in scored if s[0] > 0), key=lambda s: (-s[0], s[1]))[:k]
    if best:
        instruction = "Answer using only the context and cite passage ids."
        context = "\n".join(f"[{pid}] {text}" for _, _, pid, text in best)
    else:
        instruction = "Say that you don't know."
        context = "(no relevant passages)"
    return f"{instruction}\nContext:\n{context}\nQuestion: {question}"
```

## Explanation
Set intersection counts shared meaningful words; stop words are removed so "how" or "the" don't make every passage look relevant. When retrieval finds nothing, the prompt explicitly tells the model not to guess — a simple but effective guard against hallucination.

## Hints
1. Extract words with `re.findall(r"[a-z]+", text.lower())` and remove the stop words.
2. Score = size of the intersection; keep the original index for ties.
3. Assemble the lines exactly as shown.

## Tests
```test name="Relevant passages"
@@append
passages = [("faq-1", "Orders ship within 2 business days."), ("faq-2", "Returns are accepted within 30 days."), ("faq-3", "Refunds for returns arrive in 5 days.")]
print(build_prompt("How long do I have for returns?", passages))
print("---")
print(build_prompt("Do you sell gift cards?", passages))
@@expect
Answer using only the context and cite passage ids.
Context:
[faq-2] Returns are accepted within 30 days.
[faq-3] Refunds for returns arrive in 5 days.
Question: How long do I have for returns?
---
Say that you don't know.
Context:
(no relevant passages)
Question: Do you sell gift cards?
```
