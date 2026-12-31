---
id: bash-ex-calc
title: A tiny calculator function
kind: write
difficulty: intermediate
runtime: bash
lesson: bash-scripts
skills: bash-scripts
---
## Description
Write a function `calc A OP B` that prints the integer result for `+`, `-`, `x` (multiply) and `/` (integer division).

- Dividing by zero prints `error: division by zero` **to stderr** and returns status 1.
- An unknown operator prints `error: unknown operator OP` to stderr and returns status 2.

The tests call your function after your code.

## Objective
Use `case`, arithmetic expansion, stderr and return codes.

## Starter
```bash
#!/bin/bash
calc() {
    echo $(( $1 + $3 ))
}
```

## Solution
```bash
#!/bin/bash
calc() {
    local a="$1" op="$2" b="$3"
    case "$op" in
        +) echo $(( a + b )) ;;
        -) echo $(( a - b )) ;;
        x) echo $(( a * b )) ;;
        /)
            if (( b == 0 )); then
                echo "error: division by zero" >&2
                return 1
            fi
            echo $(( a / b )) ;;
        *)
            echo "error: unknown operator $op" >&2
            return 2 ;;
    esac
}
```

## Explanation
`case` selects the operation; `$(( ))` does integer arithmetic. Error messages go to stderr with `>&2`, and distinct return codes let callers react (`calc 1 / 0 || …`).

## Hints
1. Store the arguments in `local` variables.
2. Use `case "$op" in +) … ;; x) … ;; esac`.
3. `echo "..." >&2; return 1` for errors.

## Tests
```test name="Operations"
@@append
calc 7 + 5
calc 7 - 10
calc 6 x 7
calc 17 / 5
@@expect
12
-3
42
3
```
```test name="Errors and status codes"
@@append
calc 1 / 0 2>/dev/null; echo "status $?"
calc 2 ^ 3 2>&1; echo "status $?"
@@expect
status 1
error: unknown operator ^
status 2
```
