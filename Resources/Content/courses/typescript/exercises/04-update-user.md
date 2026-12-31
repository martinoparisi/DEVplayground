---
id: ts-ex-update-user
title: Typed partial updates
kind: write
difficulty: intermediate
runtime: typescript
lesson: ts-utility
skills: ts-utility, ts-objects
---
## Description
Given the `User` interface, define a type `UserPatch` that allows updating any field **except `id`**, with every field optional, and implement `applyPatch(user: User, patch: UserPatch): User` returning a **new** user (don't mutate the original).

Use utility types — don't write the properties of `UserPatch` by hand.

## Objective
Derive types from other types with Partial and Omit.

## Starter
```typescript
interface User {
  id: number;
  name: string;
  email: string;
  active: boolean;
}

type UserPatch = {};

function applyPatch(user: User, patch: UserPatch): User {
  return user;
}
```

## Solution
```typescript
interface User {
  id: number;
  name: string;
  email: string;
  active: boolean;
}

type UserPatch = Partial<Omit<User, "id">>;

function applyPatch(user: User, patch: UserPatch): User {
  return { ...user, ...patch };
}
```

## Explanation
`Omit<User, "id">` removes the id; `Partial<...>` makes the remaining fields optional. Spreading into a new object leaves the original untouched.

## Hints
1. Remove `id` with `Omit<User, "id">`.
2. Wrap it in `Partial<...>` to make the fields optional.
3. Return `{ ...user, ...patch }`.

## Tests
```test name="Applies the patch without mutating"
@@append
const u: User = { id: 1, name: "Ada", email: "ada@x.com", active: true };
const v = applyPatch(u, { email: "ada@new.com", active: false });
console.log(v.email, v.active, u.email, v.id);
@@expect
ada@new.com false ada@x.com 1
```
```test name="id cannot be patched (type error expected)"
@@append
const u2: User = { id: 1, name: "A", email: "a", active: true };
// @ts-expect-error id is not part of UserPatch
applyPatch(u2, { id: 2 });
console.log("checked");
@@expect
checked
```

## Checks
- require `Partial\s*<` Use the Partial utility type.
- require `Omit\s*<` Use the Omit utility type.
