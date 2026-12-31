## Predicting the next token

A large language model (LLM) does one thing: given a sequence of **tokens**, it outputs a probability for every possible next token. Generating text means picking a token, appending it, and repeating. Everything else — answering questions, writing code, translating — emerges from doing this extremely well, after training on huge amounts of text to predict the next token.

## Tokens are pieces of words

Models don't see characters or whole words: they see **tokens** from a fixed vocabulary (often 50k–200k entries). Common words are single tokens, rare words are split into pieces. **Byte-pair encoding** (BPE) builds such a vocabulary by repeatedly merging the most frequent pair of adjacent symbols:

```python
from collections import Counter

corpus = ["low", "lower", "lowest", "newer", "wider", "new"]
words = [list(w) + ["</w>"] for w in corpus]          # start from characters

def most_frequent_pair(words):
    pairs = Counter()
    for symbols in words:
        pairs.update(zip(symbols, symbols[1:]))
    return pairs.most_common(1)[0][0]

def merge(words, pair):
    merged = []
    for symbols in words:
        out, i = [], 0
        while i < len(symbols):
            if i + 1 < len(symbols) and (symbols[i], symbols[i + 1]) == pair:
                out.append(symbols[i] + symbols[i + 1]); i += 2
            else:
                out.append(symbols[i]); i += 1
        merged.append(out)
    return merged

for step in range(5):
    pair = most_frequent_pair(words)
    words = merge(words, pair)
    print(f"merge {step + 1}: {pair[0]} + {pair[1]}")
print(words[1], words[2])
```

After a few merges, frequent fragments like `low` and `er` become single tokens. Real tokenizers work on bytes, so any text (emoji, code, any language) can be encoded.

## Why tokens matter to you

- **Context window**: models read a limited number of tokens at once (prompt + answer).
- **Cost and speed**: APIs charge per token, and generation time grows with output tokens.
- **Quirks**: counting letters or reversing words is hard for models because they see tokens, not characters. A rough rule for English: 1 token ≈ ¾ of a word.

```quiz id=llm-tok-q1 type=single skill=llm-tokens
? What does a language model output at each generation step?
+ A probability distribution over the next token
- A complete sentence
- The meaning of the prompt as a database query
- A single fixed answer
> Text is produced one token at a time by sampling from that distribution.
```

```quiz id=llm-tok-q2 type=truefalse skill=llm-tokens
? A rare word is usually split into several tokens.
= true
> BPE vocabularies keep frequent words whole and build rare ones from pieces.
```

```exercise
llm-ex-bpe
```

> [!SUMMARY]
> - LLMs predict the next token; generation repeats that prediction.
> - BPE builds a vocabulary by merging frequent symbol pairs; rare words become several tokens.
> - Tokens determine context limits, cost and some surprising failure modes.
