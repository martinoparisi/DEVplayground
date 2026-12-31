---
id: swift-ex-parse-scores
title: Parse scores safely
kind: write
difficulty: beginner
runtime: swift
lesson: swift-intro
skills: swift-basics
---
## Description
Write `func summary(_ inputs: [String]) -> String` that converts each string to an `Int`, **ignoring** strings that aren't integers, and returns:

- `"no valid scores"` if none are valid;
- otherwise `"count C, best B, average A"` where the average has one decimal.

Don't use `!` (force unwrap).

## Objective
Handle optionals without crashing.

## Starter
```swift
import Foundation

func summary(_ inputs: [String]) -> String {
    return ""
}
```

## Solution
```swift
import Foundation

func summary(_ inputs: [String]) -> String {
    let scores = inputs.compactMap { Int($0) }
    guard let best = scores.max() else {
        return "no valid scores"
    }
    let average = Double(scores.reduce(0, +)) / Double(scores.count)
    return "count \(scores.count), best \(best), average \(String(format: "%.1f", average))"
}
```

## Explanation
`compactMap` turns `Int?` results into a list of valid integers. `scores.max()` is optional (an empty array has no max), so `guard let` handles the empty case and unwraps the value.

## Hints
1. `inputs.compactMap { Int($0) }` keeps only the valid numbers.
2. `scores.max()` returns an optional — unwrap it with `guard let`.
3. Format the average with `String(format: "%.1f", value)` — it comes from `import Foundation`.

## Tests
```test name="Mixed input"
@@append
print(summary(["80", "x", "95", "70"]))
@@expect
count 3, best 95, average 81.7
```
```test name="Nothing valid"
@@append
print(summary(["a", ""]))
@@expect
no valid scores
```

## Checks
- forbid `[A-Za-z0-9_)\]]!(?!=)` Avoid force unwrapping with !.
