---
id: ng-ex-validators
title: Form validators
kind: write
difficulty: intermediate
runtime: typescript
lesson: ng-routing
skills: ng-routing
---
## Description
Write Angular-style validator functions (each returns `null` when valid):

- `required` → `{ required: true }` for `null`, `undefined` or blank strings;
- `pattern(regex)` → `{ pattern: { requiredPattern: regex.source } }` when a non-empty value doesn't match (empty values are valid: that's `required`'s job);
- `range(min, max)` → `{ range: { min, max, actual } }` when a number is outside `[min, max]`;
- `validate(value, validators)` merges all error objects into one, or returns `null`.

## Objective
Write small composable functions with a shared type.

## Starter
```typescript
type ValidationErrors = Record<string, unknown> | null;
type ValidatorFn = (value: unknown) => ValidationErrors;

const required: ValidatorFn = () => null;
const pattern = (regex: RegExp): ValidatorFn => () => null;
const range = (min: number, max: number): ValidatorFn => () => null;

function validate(value: unknown, validators: ValidatorFn[]): ValidationErrors {
  return null;
}
```

## Solution
```typescript
type ValidationErrors = Record<string, unknown> | null;
type ValidatorFn = (value: unknown) => ValidationErrors;

const isEmpty = (value: unknown) => value === null || value === undefined || String(value).trim() === "";

const required: ValidatorFn = value => (isEmpty(value) ? { required: true } : null);

const pattern = (regex: RegExp): ValidatorFn => value =>
  isEmpty(value) || regex.test(String(value)) ? null : { pattern: { requiredPattern: regex.source } };

const range = (min: number, max: number): ValidatorFn => value => {
  if (isEmpty(value)) return null;
  const actual = Number(value);
  return actual >= min && actual <= max ? null : { range: { min, max, actual } };
};

function validate(value: unknown, validators: ValidatorFn[]): ValidationErrors {
  const errors = validators.map(v => v(value)).filter((e): e is Record<string, unknown> => e !== null);
  return errors.length ? Object.assign({}, ...errors) : null;
}
```

## Explanation
Each validator checks one rule and ignores empty values (except `required`), so they combine freely. `validate` runs them all and merges the error objects — exactly how Angular reports `control.errors`.

## Hints
1. Write a helper `isEmpty(value)`.
2. `pattern` and `range` are *factories*: functions that return a `ValidatorFn`.
3. In `validate`, filter out `null`s and `Object.assign({}, ...errors)`.

## Tests
```test name="Individual validators"
@@append
const zip = pattern(/^\d{5}$/);
console.log(JSON.stringify([required(""), required("x"), zip("1234"), zip("12345"), zip(""), range(1, 10)(11), range(1, 10)("5")]));
@@expect
[{"required":true},null,{"pattern":{"requiredPattern":"^\\d{5}$"}},null,null,{"range":{"min":1,"max":10,"actual":11}},null]
```
```test name="Combined"
@@append
console.log(JSON.stringify(validate("abc", [required, pattern(/^\d+$/), range(0, 5)])));
console.log(JSON.stringify(validate("", [required, pattern(/^\d+$/)])));
console.log(JSON.stringify(validate("3", [required, pattern(/^\d+$/), range(0, 5)])));
@@expect
{"pattern":{"requiredPattern":"^\\d+$"},"range":{"min":0,"max":5,"actual":null}}
{"required":true}
null
```
