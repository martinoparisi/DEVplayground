---
id: react-proj-expenses-2
title: "Expense tracker 2/3: a validated form"
kind: project
difficulty: intermediate
runtime: web
project: react-proj-expenses
skills: react-project, react-forms, react-state
---
## Description
Let the user add expenses:

- keep the expenses in state, starting from `EXPENSES`;
- add a `<form class="add">` with controlled `<input name="description">`, `<input name="amount" type="number">`, a `<select name="category">` (`Food`, `Transport`, `Fun`, `Other`, default `Food`) and an `Add` button;
- on submit, show `<p class="error">Description is required</p>` for a blank description, or `<p class="error">Amount must be greater than zero</p>` when the amount is not a positive number — and add nothing;
- otherwise add the expense **at the top** of the table with today's date (`YYYY-MM-DD`) and a new unique id, clear description and amount, and remove the error. The total updates by itself.

## Objective
Handle a controlled form, validate input and update a list immutably.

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
import { createRoot } from "react-dom/client";

const EXPENSES = [
  { id: 1, date: "2026-03-02", description: "Groceries", category: "Food", amount: 42.5 },
  { id: 2, date: "2026-03-03", description: "Train ticket", category: "Transport", amount: 12 },
  { id: 3, date: "2026-03-05", description: "Pizza with friends", category: "Food", amount: 18.75 },
  { id: 4, date: "2026-03-08", description: "Cinema", category: "Fun", amount: 9.5 },
];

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
  const total = EXPENSES.reduce((sum, e) => sum + e.amount, 0);
  return (
    <main>
      <h1>Expenses</h1>
      <ExpenseTable expenses={EXPENSES} />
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

## Explanation
The form owns its draft values and reports a finished expense through the `onAdd` callback: the list stays in `App`, the only component that changes it. `[newItem, ...expenses]` creates a new array, so React sees the change; the total is still derived, never stored.

## Hints
1. `const [expenses, setExpenses] = useState(EXPENSES);` in `App`.
2. In the form, one `useState` per field; `event.preventDefault()` in `onSubmit`, then validate with `description.trim()` and `Number(amount) > 0`.
3. New id: `Math.max(0, ...expenses.map(e => e.id)) + 1`; date: `new Date().toISOString().slice(0, 10)`.

## Tests
```test name="Invalid input shows an error and adds nothing"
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
  await set("description", "  "); await set("amount", "5"); await submit();
  const first = document.querySelector(".error")?.textContent;
  await set("description", "Book"); await set("amount", "0"); await submit();
  const second = document.querySelector(".error")?.textContent;
  return first === "Description is required" && second === "Amount must be greater than zero" &&
    document.querySelectorAll("table.expenses tbody tr").length === 4;
})()
```
```test name="A valid expense goes on top"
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
  await set("description", "Book"); await set("amount", "15.2"); await set("category", "Other"); await submit();
  const cells = [...document.querySelector("table.expenses tbody tr").children].map(td => td.textContent);
  return /^\d{4}-\d{2}-\d{2}$/.test(cells[0]) && cells.slice(1).join("|") === "Book|Other|€15.20" &&
    document.querySelector(".error") === null && form.elements.description.value === "" && form.elements.amount.value === "" &&
    document.querySelectorAll("table.expenses tbody tr").length === 5 && document.querySelector(".total").textContent === "Total: €97.95";
})()
```
