## Instructions without guessing

Imagine explaining to someone how to make tea — someone who follows every word literally and knows nothing. "Boil water" is already too vague: in what? how much? when is it "boiled"? Computers are that literal reader. Programming is the craft of writing instructions so precise that nothing is left to interpretation.

An **algorithm** is a finite, ordered list of unambiguous steps that solves a problem. Three properties matter:

- **Unambiguous** — every step has exactly one meaning.
- **Ordered** — it is clear which step comes next.
- **Terminating** — it eventually stops with a result.

> [!DEFINITION] Algorithm
> A precise, step-by-step procedure that takes some input, transforms it, and produces an output in a finite number of steps.

## From vague to precise

"Find the biggest number in a list" sounds clear to a human. As an algorithm:

1. Remember the first number as the *largest so far*.
2. For each remaining number: if it is greater than the largest so far, remember it instead.
3. When no numbers are left, the largest so far is the answer.

That is **pseudocode** — structured, precise English. Translated into Python it is almost line for line:

```python
numbers = [12, 45, 7, 45, 31]
largest = numbers[0]
for n in numbers[1:]:
    if n > largest:
        largest = n
print(largest)
```

> [!TIP] Write the steps first
> Before typing code, write the steps in plain language. If you can't explain the algorithm in words, the code won't explain it either.

```quiz id=fun-alg-q1 type=multiple skill=fun-algorithms
? Which of these are problems with the instruction "repeat until it looks done"? Select all that apply.
+ "Looks done" is ambiguous
+ It may never terminate
- It is too short
> An algorithm needs a precise stopping condition. "Looks done" means different things to different readers and might never be true.
```

## Interpreters and compilers

Computers execute **machine code** — numeric instructions for the processor. Languages people read must be translated:

- A **compiler** translates the whole program into machine code (or another lower-level form) *before* it runs. C, C++, Rust, Go and Swift work this way. Many errors are found at compile time.
- An **interpreter** reads the program and executes it directly, statement by statement. Python and JavaScript are usually run like this (with an internal compilation step to bytecode or JIT-compiled code).

In Dev Playground you can see both: Python starts immediately, while a C program shows a separate *compile* time before it runs.

```quiz id=fun-alg-q2 type=single skill=fun-algorithms
? A C program has a type error on line 40. When is it reported?
+ When the compiler translates the program, before anything runs
- When execution reaches line 40
- Never — C ignores type errors
> Compiled languages check the whole program first; the program never starts until it compiles.
```

## Same algorithm, many languages

The algorithm is the idea; the language is only how you write it down. Here is the *largest number* algorithm in JavaScript:

```javascript
const numbers = [12, 45, 7, 45, 31];
let largest = numbers[0];
for (const n of numbers.slice(1)) {
  if (n > largest) largest = n;
}
console.log(largest);
```

The syntax differs; the steps are identical. That is why learning to think in algorithms transfers between languages.

```quiz id=fun-alg-q3 type=truefalse skill=fun-algorithms
? An algorithm is tied to one programming language.
= false
> Algorithms are language-independent ideas. Any general-purpose language can express them.
```

```exercise
fun-ex-max-of-three
```

> [!SUMMARY]
> - An algorithm is an unambiguous, ordered, terminating list of steps.
> - Write pseudocode before code.
> - Compilers translate before running; interpreters execute statement by statement.
> - The same algorithm can be written in any language.
