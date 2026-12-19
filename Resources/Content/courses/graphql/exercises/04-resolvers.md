---
id: gql-ex-resolvers
title: Batch away the N+1 problem
kind: write
difficulty: advanced
runtime: web
lesson: gql-resolvers
skills: gql-resolvers
---
## Description
`db.js` simulates a database: `loadOrdersByCustomer(ids)` returns all orders of several customers in **one** call and increments `db.calls`. Complete `server.js`:

- schema: `Customer { id: ID!, name: String!, orders: [Order!]! }`, `Order { id: ID!, total: Float! }`, `Query { customers: [Customer!]! }`;
- `Customer.orders` must be resolved with a **batching loader**: collect the customer ids requested during the same tick, call `loadOrdersByCustomer` once with all of them, and resolve each customer's promise with its orders;
- expose `window.run(query)` returning `graphql.graphql({ schema, rootValue, source: query })` with a **fresh** loader per call.

Querying all customers with their orders must call the database **once**.

## Objective
Implement the DataLoader pattern.

## Starter
```html file=index.html
<!doctype html>
<html><head><meta charset="utf-8"><script src="dplib://graphql.js"></script></head>
<body><script src="db.js"></script><script src="server.js"></script></body></html>
```
```javascript file=db.js
window.db = {
  calls: 0,
  customers: [{ id: "1", name: "Ada" }, { id: "2", name: "Alan" }, { id: "3", name: "Grace" }],
  orders: [{ id: "o1", customerId: "1", total: 30 }, { id: "o2", customerId: "1", total: 12.5 }, { id: "o3", customerId: "3", total: 8 }],
  loadOrdersByCustomer(ids) {
    this.calls++;
    return Promise.resolve(this.orders.filter(o => ids.includes(o.customerId)));
  },
};
```
```javascript file=server.js
const schema = graphql.buildSchema(`
  type Order { id: ID!, total: Float! }
  type Customer { id: ID!, name: String!, orders: [Order!]! }
  type Query { customers: [Customer!]! }
`);

window.run = source => {
  const rootValue = {
    customers: () => db.customers.map(c => ({ ...c, orders: () => db.loadOrdersByCustomer([c.id]) })),
  };
  return graphql.graphql({ schema, rootValue, source });
};
```

## Solution
```html file=index.html
<!doctype html>
<html><head><meta charset="utf-8"><script src="dplib://graphql.js"></script></head>
<body><script src="db.js"></script><script src="server.js"></script></body></html>
```
```javascript file=db.js
window.db = {
  calls: 0,
  customers: [{ id: "1", name: "Ada" }, { id: "2", name: "Alan" }, { id: "3", name: "Grace" }],
  orders: [{ id: "o1", customerId: "1", total: 30 }, { id: "o2", customerId: "1", total: 12.5 }, { id: "o3", customerId: "3", total: 8 }],
  loadOrdersByCustomer(ids) {
    this.calls++;
    return Promise.resolve(this.orders.filter(o => ids.includes(o.customerId)));
  },
};
```
```javascript file=server.js
const schema = graphql.buildSchema(`
  type Order { id: ID!, total: Float! }
  type Customer { id: ID!, name: String!, orders: [Order!]! }
  type Query { customers: [Customer!]! }
`);

function createOrdersLoader() {
  let pending = [];
  return {
    load(customerId) {
      return new Promise((resolve, reject) => {
        pending.push({ customerId, resolve, reject });
        if (pending.length === 1) {
          queueMicrotask(async () => {
            const batch = pending;
            pending = [];
            try {
              const orders = await db.loadOrdersByCustomer([...new Set(batch.map(p => p.customerId))]);
              batch.forEach(p => p.resolve(orders.filter(o => o.customerId === p.customerId)));
            } catch (error) {
              batch.forEach(p => p.reject(error));
            }
          });
        }
      });
    },
  };
}

window.run = source => {
  const loader = createOrdersLoader();
  const rootValue = {
    customers: () => db.customers.map(c => ({ ...c, orders: () => loader.load(c.id) })),
  };
  return graphql.graphql({ schema, rootValue, source });
};
```

## Explanation
Every `orders` resolver asks the loader for one customer. The first request schedules a microtask; by the time it runs, all sibling resolvers have queued their ids, so a single database call serves the whole batch. A new loader per request keeps caches from leaking between users.

## Hints
1. Keep a `pending` array of `{ customerId, resolve }`; schedule the flush with `queueMicrotask` when the first item arrives.
2. In the flush, call `db.loadOrdersByCustomer` once with all ids and resolve each promise with its customer's orders.
3. Create the loader inside `window.run` so every query gets a fresh one.

## Tests
```test name="Correct data"
run("{ customers { name orders { total } } }").then(r => !r.errors && r.data.customers.map(c => c.name + ":" + c.orders.map(o => o.total).join("+")).join(" ") === "Ada:30+12.5 Alan: Grace:8")
```
```test name="One database call per query"
(async () => { const before = db.calls; await run("{ customers { orders { id } } }"); return db.calls - before === 1; })()
```
