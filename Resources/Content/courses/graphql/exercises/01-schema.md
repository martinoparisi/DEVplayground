---
id: gql-ex-schema
title: Your first schema
kind: write
difficulty: beginner
runtime: web
lesson: gql-schema
skills: gql-schema
---
## Description
In `schema.js`, using `graphql.buildSchema`, define:

- type `Task` with `id: ID!`, `title: String!`, `done: Boolean!`;
- type `Query` with `tasks(done: Boolean): [Task!]!` (filters by `done` when the argument is given) and `task(id: ID!): Task` (null when not found).

Assign the schema to `window.taskSchema` and the root resolvers to `window.taskRoot`. The data is already in `tasks`.

## Objective
Write SDL and matching root resolvers.

## Starter
```html file=index.html
<!doctype html>
<html><head><meta charset="utf-8"><script src="dplib://graphql.js"></script></head>
<body><script src="schema.js"></script></body></html>
```
```javascript file=schema.js
const tasks = [
  { id: "1", title: "Write schema", done: true },
  { id: "2", title: "Add resolvers", done: false },
  { id: "3", title: "Test queries", done: false },
];
window.taskSchema = graphql.buildSchema(`type Query { hello: String }`);
window.taskRoot = { hello: () => "hi" };
```

## Solution
```html file=index.html
<!doctype html>
<html><head><meta charset="utf-8"><script src="dplib://graphql.js"></script></head>
<body><script src="schema.js"></script></body></html>
```
```javascript file=schema.js
const tasks = [
  { id: "1", title: "Write schema", done: true },
  { id: "2", title: "Add resolvers", done: false },
  { id: "3", title: "Test queries", done: false },
];
window.taskSchema = graphql.buildSchema(`
  type Task { id: ID!, title: String!, done: Boolean! }
  type Query {
    tasks(done: Boolean): [Task!]!
    task(id: ID!): Task
  }
`);
window.taskRoot = {
  tasks: ({ done }) => (done === undefined || done === null ? tasks : tasks.filter(t => t.done === done)),
  task: ({ id }) => tasks.find(t => t.id === id) ?? null,
};
```

## Explanation
`buildSchema` parses the SDL; the root object provides a resolver for each `Query` field, receiving the arguments as an object. Returning `null` for a missing task is allowed because `task` is nullable.

## Hints
1. Declare `type Task { … }` and `type Query { … }` in the SDL string.
2. Root resolvers receive arguments: `tasks: ({ done }) => …`.
3. Treat a missing `done` argument as "no filter".

## Tests
```test name="All and filtered tasks"
graphql.graphql({ schema: taskSchema, rootValue: taskRoot, source: "{ all: tasks { id } open: tasks(done: false) { title } }" })
  .then(r => !r.errors && r.data.all.length === 3 && r.data.open.map(t => t.title).join() === "Add resolvers,Test queries")
```
```test name="Single task and nulls"
graphql.graphql({ schema: taskSchema, rootValue: taskRoot, source: '{ a: task(id: "1") { title done } b: task(id: "9") { title } }' })
  .then(r => !r.errors && r.data.a.done === true && r.data.b === null)
```
```test name="Types are validated" hidden
graphql.graphql({ schema: taskSchema, rootValue: taskRoot, source: "{ tasks { owner } }" }).then(r => Array.isArray(r.errors) && r.errors.length > 0)
```
