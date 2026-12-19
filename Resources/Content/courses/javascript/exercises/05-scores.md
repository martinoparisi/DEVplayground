---
id: js-ex-scores
title: Class report with array methods
kind: write
difficulty: intermediate
runtime: node
lesson: js-arrays
skills: js-arrays
---
## Description
Given an array of `{ name, score }` objects, write `report(students)` that returns an object with:

- `passed`: the names of students with a score of **60 or more**, sorted alphabetically;
- `average`: the average score rounded to **one decimal** (as a number), or `0` for an empty array;
- `best`: the name of the student with the highest score (the first one on ties), or `null` if empty.

Use array methods (`filter`, `map`, `reduce`, `sort`) rather than `for` loops.

## Objective
Combine array methods to answer questions about data.

## Starter
```javascript
function report(students) {
  return { passed: [], average: 0, best: null };
}
```

## Solution
```javascript
function report(students) {
  if (students.length === 0) return { passed: [], average: 0, best: null };
  const passed = students.filter((s) => s.score >= 60).map((s) => s.name).sort();
  const total = students.reduce((sum, s) => sum + s.score, 0);
  const average = Math.round((total / students.length) * 10) / 10;
  const best = students.reduce((top, s) => (s.score > top.score ? s : top)).name;
  return { passed, average, best };
}
```

## Explanation
`filter` + `map` + `sort` builds the list of names. `reduce` sums the scores, and a second `reduce` keeps the best student so far (using `>` keeps the first on ties). `Math.round(x * 10) / 10` rounds to one decimal while staying a number.

## Hints
1. `students.filter(s => s.score >= 60).map(s => s.name)` gives the names; strings sort alphabetically with `.sort()`.
2. Sum with `reduce((sum, s) => sum + s.score, 0)`; round with `Math.round(x * 10) / 10`.
3. For the best student, `reduce` without an initial value and keep `s.score > top.score ? s : top`. Handle the empty array first.

## Tests
```test name="Typical class"
@@append
console.log(JSON.stringify(report([
  { name: "Zoe", score: 75 }, { name: "Adam", score: 58 }, { name: "Mia", score: 91 }, { name: "Ben", score: 60 },
])));
@@expect
{"passed":["Ben","Mia","Zoe"],"average":71,"best":"Mia"}
```
```test name="Rounding and ties"
@@append
console.log(JSON.stringify(report([{ name: "A", score: 70 }, { name: "B", score: 70 }, { name: "C", score: 61 }])));
@@expect
{"passed":["A","B","C"],"average":67,"best":"A"}
```
```test name="Empty" hidden
@@append
console.log(JSON.stringify(report([])));
@@expect
{"passed":[],"average":0,"best":null}
```
```test name="One decimal" hidden
@@append
console.log(report([{ name: "X", score: 50 }, { name: "Y", score: 55 }, { name: "Z", score: 61 }]).average);
@@expect
55.3
```

## Checks
- forbid `\bfor\s*\(` Use array methods instead of for loops.
