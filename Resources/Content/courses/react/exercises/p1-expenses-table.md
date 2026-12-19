---
id: react-proj-expenses-1
title: "Expense tracker 1/3: components and lists"
kind: project
difficulty: intermediate
runtime: web
project: react-proj-expenses
skills: react-project, react-components
---
## Description
`EXPENSES` holds four sample expenses. Render them:

- a `<table class="expenses">` with a header row and, in `<tbody>`, one `<tr>` per expense with four cells: date, description, category and amount;
- the amount cell has the class `amount` and shows euros with two decimals, e.g. `€42.50` — write a `formatEuro(amount)` function;
- below the table, `<p class="total">Total: €82.75</p>` with the sum of all amounts.

Split the UI into an `ExpenseRow` component (one row, receives `expense` as a prop) and an `ExpenseTable` component (receives `expenses`).

## Objective
Build a UI from small components that receive data through props.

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

function App() {
  return <h1>Expenses</h1>;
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

## Explanation
Each component is a function of its props. `ExpenseTable` maps the array to rows with a stable `key` (the id), and the total is computed during render with `reduce` — no state is needed yet because nothing changes.

## Hints
1. `function ExpenseRow({ expense }) { return <tr>…</tr>; }`
2. In the table: `{expenses.map(e => <ExpenseRow key={e.id} expense={e} />)}`.
3. `"€" + amount.toFixed(2)` formats the amount; `EXPENSES.reduce((sum, e) => sum + e.amount, 0)` is the total.

## Tests
```test name="One row per expense"
document.querySelectorAll("table.expenses tbody tr").length === 4 &&
  [...document.querySelector("table.expenses tbody tr").children].map(td => td.textContent).join("|") === "2026-03-02|Groceries|Food|€42.50"
```
```test name="Amounts have two decimals"
[...document.querySelectorAll("td.amount")].map(td => td.textContent).join() === "€42.50,€12.00,€18.75,€9.50"
```
```test name="Total"
document.querySelector(".total").textContent === "Total: €82.75"
```
