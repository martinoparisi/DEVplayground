---
id: react-proj-expenses-3
title: "Expense tracker 3/3: filters, summary and persistence"
kind: project
difficulty: advanced
runtime: web
project: react-proj-expenses
skills: react-project, react-effects, react-state
---
## Description
Finish the tracker:

- a `<select class="filter">` with `All` and the four categories: the table and the total show only the selected category;
- a `<ul class="summary">` with one `<li>` per category that has expenses, like `Food: €61.25`, sorted from the highest spending — it always covers **all** expenses, not only the filtered ones;
- persistence: save the expenses as JSON in `localStorage` under the key `expenses` whenever they change, and start from the saved list when there is one (otherwise from `EXPENSES`).

## Objective
Derive views from state and synchronise state with the outside world in an effect.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://react.js"></script>
  <script src="dplib://jsx.js"></script>
</head>
<body>
  <div id="root"></div>
  <script type="text/jsx" src="App.jsx"></script>
</body>
</html>
```
```jsx file=App.jsx
import { useState } from "react";
import { createRoot } from "react-dom/client";

const EXPENSES = [
  { id: 1, date: "2026-03-02", description: "Groceries", category: "Food", amount: 42.5 },
  { id: 2, date: "2026-03-03", description: "Train ticket", category: "Transport", amount: 12 },
  { id: 3, date: "2026-03-05", description: "Pizza with friends", category: "Food", amount: 18.75 },
  { id: 4, date: "2026-03-08", description: "Cinema", category: "Fun", amount: 9.5 },
];

const CATEGORIES = ["Food", "Transport", "Fun", "Other"];

function ExpenseForm({ onAdd }) {
  const [description, setDescription] = useState("");
  const [amount, setAmount] = useState("");
  const [category, setCategory] = useState("Food");
  const [error, setError] = useState(null);

  function submit(event) {
    event.preventDefault();
    const value = Number(amount);
    if (!description.trim()) return setError("Description is required");
    if (!(value > 0)) return setError("Amount must be greater than zero");
    onAdd({ description: description.trim(), category, amount: value });
    setDescription("");
    setAmount("");
    setError(null);
  }

  return (
    <form className="add" onSubmit={submit}>
      <input name="description" placeholder="Description" value={description} onChange={e => setDescription(e.target.value)} />
      <input name="amount" type="number" step="0.01" placeholder="Amount" value={amount} onChange={e => setAmount(e.target.value)} />
      <select name="category" value={category} onChange={e => setCategory(e.target.value)}>
        {CATEGORIES.map(c => <option key={c}>{c}</option>)}
      </select>
      <button>Add</button>
      {error && <p className="error">{error}</p>}
    </form>
  );
}

function formatEuro(amount) {
  return "€" + amount.toFixed(2);
}

function ExpenseRow({ expense }) {
  return (
    <tr>
      <td>{expense.date}</td>
      <td>{expense.description}</td>
      <td>{expense.category}</td>
      <td className="amount">{formatEuro(expense.amount)}</td>
    </tr>
  );
}

function ExpenseTable({ expenses }) {
  return (
    <table className="expenses">
      <thead>
        <tr><th>Date</th><th>Description</th><th>Category</th><th>Amount</th></tr>
      </thead>
      <tbody>
        {expenses.map(e => <ExpenseRow key={e.id} expense={e} />)}
      </tbody>
    </table>
  );
}

function App() {
  const [expenses, setExpenses] = useState(EXPENSES);

  function add(expense) {
    const id = Math.max(0, ...expenses.map(e => e.id)) + 1;
    const date = new Date().toISOString().slice(0, 10);
    setExpenses([{ id, date, ...expense }, ...expenses]);
  }

  const total = expenses.reduce((sum, e) => sum + e.amount, 0);
  return (
    <main>
      <h1>Expenses</h1>
      <ExpenseForm onAdd={add} />
      <ExpenseTable expenses={expenses} />
      <p className="total">Total: {formatEuro(total)}</p>
    </main>
  );
}

createRoot(document.getElementById("root")).render(<App />);
```

## Solution
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://react.js"></script>
  <script src="dplib://jsx.js"></script>
</head>
<body>
  <div id="root"></div>
  <script type="text/jsx" src="App.jsx"></script>
</body>
</html>
```
```jsx file=App.jsx
import { useEffect, useState } from "react";
import { createRoot } from "react-dom/client";

const EXPENSES = [
  { id: 1, date: "2026-03-02", description: "Groceries", category: "Food", amount: 42.5 },
  { id: 2, date: "2026-03-03", description: "Train ticket", category: "Transport", amount: 12 },
  { id: 3, date: "2026-03-05", description: "Pizza with friends", category: "Food", amount: 18.75 },
  { id: 4, date: "2026-03-08", description: "Cinema", category: "Fun", amount: 9.5 },
];

const CATEGORIES = ["Food", "Transport", "Fun", "Other"];

function ExpenseForm({ onAdd }) {
  const [description, setDescription] = useState("");
  const [amount, setAmount] = useState("");
  const [category, setCategory] = useState("Food");
  const [error, setError] = useState(null);

  function submit(event) {
    event.preventDefault();
    const value = Number(amount);
    if (!description.trim()) return setError("Description is required");
    if (!(value > 0)) return setError("Amount must be greater than zero");
    onAdd({ description: description.trim(), category, amount: value });
    setDescription("");
    setAmount("");
    setError(null);
  }

  return (
    <form className="add" onSubmit={submit}>
      <input name="description" placeholder="Description" value={description} onChange={e => setDescription(e.target.value)} />
      <input name="amount" type="number" step="0.01" placeholder="Amount" value={amount} onChange={e => setAmount(e.target.value)} />
      <select name="category" value={category} onChange={e => setCategory(e.target.value)}>
        {CATEGORIES.map(c => <option key={c}>{c}</option>)}
      </select>
      <button>Add</button>
      {error && <p className="error">{error}</p>}
    </form>
  );
}

function formatEuro(amount) {
  return "€" + amount.toFixed(2);
}

function ExpenseRow({ expense }) {
  return (
    <tr>
      <td>{expense.date}</td>
      <td>{expense.description}</td>
      <td>{expense.category}</td>
      <td className="amount">{formatEuro(expense.amount)}</td>
    </tr>
  );
}

function ExpenseTable({ expenses }) {
  return (
    <table className="expenses">
      <thead>
        <tr><th>Date</th><th>Description</th><th>Category</th><th>Amount</th></tr>
      </thead>
      <tbody>
        {expenses.map(e => <ExpenseRow key={e.id} expense={e} />)}
      </tbody>
    </table>
  );
}

function Summary({ expenses }) {
  const totals = {};
  for (const e of expenses) totals[e.category] = (totals[e.category] ?? 0) + e.amount;
  const rows = Object.entries(totals).sort((a, b) => b[1] - a[1]);
  return (
    <ul className="summary">
      {rows.map(([category, sum]) => <li key={category}>{category}: {formatEuro(sum)}</li>)}
    </ul>
  );
}

function loadExpenses() {
  const saved = localStorage.getItem("expenses");
  return saved ? JSON.parse(saved) : EXPENSES;
}

function App() {
  const [expenses, setExpenses] = useState(loadExpenses);
  const [filter, setFilter] = useState("All");

  useEffect(() => {
    localStorage.setItem("expenses", JSON.stringify(expenses));
  }, [expenses]);

  function add(expense) {
    const id = Math.max(0, ...expenses.map(e => e.id)) + 1;
    const date = new Date().toISOString().slice(0, 10);
    setExpenses([{ id, date, ...expense }, ...expenses]);
  }

  const visible = filter === "All" ? expenses : expenses.filter(e => e.category === filter);
  const total = visible.reduce((sum, e) => sum + e.amount, 0);
  return (
    <main>
      <h1>Expenses</h1>
      <ExpenseForm onAdd={add} />
      <select className="filter" value={filter} onChange={e => setFilter(e.target.value)}>
        {["All", ...CATEGORIES].map(c => <option key={c}>{c}</option>)}
      </select>
      <ExpenseTable expenses={visible} />
      <p className="total">Total: {formatEuro(total)}</p>
      <Summary expenses={expenses} />
    </main>
  );
}

createRoot(document.getElementById("root")).render(<App />);
```

## Explanation
The filter is the only new piece of state: visible rows, the total and the summary are all computed from `expenses` and `filter` on every render. Saving is a side effect, so it lives in `useEffect` with `[expenses]` as dependency; the lazy initializer `useState(loadExpenses)` reads storage only once.

## Hints
1. `const [filter, setFilter] = useState("All")`, then `const visible = filter === "All" ? expenses : expenses.filter(…)`.
2. Summary: accumulate totals per category in an object, then `Object.entries(totals).sort((a, b) => b[1] - a[1])`.
3. `useEffect(() => localStorage.setItem("expenses", JSON.stringify(expenses)), [expenses])`; initial state `useState(() => JSON.parse(localStorage.getItem("expenses")) ?? EXPENSES)`.

## Tests
```test name="Summary sorted by spending"
[...document.querySelectorAll("ul.summary li")].map(li => li.textContent).join("|") === "Food: €61.25|Transport: €12.00|Fun: €9.50"
```
```test name="Filter by category"
(async () => {
  const select = document.querySelector("select.filter");
  const choose = async value => {
    Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype, "value").set.call(select, value);
    select.dispatchEvent(new Event("change", { bubbles: true }));
    await new Promise(r => setTimeout(r, 30));
  };
  await choose("Food");
  const food = document.querySelectorAll("table.expenses tbody tr").length === 2 && document.querySelector(".total").textContent === "Total: €61.25";
  const summary = document.querySelectorAll("ul.summary li").length === 3;
  await choose("All");
  return food && summary && document.querySelectorAll("table.expenses tbody tr").length === 4;
})()
```
```test name="Expenses are saved"
(async () => {
  const form = document.querySelector("form.add");
  const set = async (name, value) => {
    const el = form.elements[name];
    const proto = el.tagName === "SELECT" ? HTMLSelectElement.prototype : HTMLInputElement.prototype;
    Object.getOwnPropertyDescriptor(proto, "value").set.call(el, value);
    el.dispatchEvent(new Event(el.tagName === "SELECT" ? "change" : "input", { bubbles: true }));
    await new Promise(r => setTimeout(r, 20));
  };
  const submit = async () => { form.requestSubmit(); await new Promise(r => setTimeout(r, 40)); };
  const before = JSON.parse(localStorage.getItem("expenses")).length;
  await set("description", "Concert"); await set("amount", "30"); await set("category", "Fun"); await submit();
  const saved = JSON.parse(localStorage.getItem("expenses"));
  return before === 4 && saved.length === 5 && saved[0].description === "Concert" &&
    document.querySelector("ul.summary li").textContent === "Food: €61.25" &&
    [...document.querySelectorAll("ul.summary li")][1].textContent === "Fun: €39.50";
})()
```
