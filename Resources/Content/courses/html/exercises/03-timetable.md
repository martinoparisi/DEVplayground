---
id: html-ex-timetable
title: Accessible timetable
kind: write
difficulty: beginner
runtime: web
lesson: html-lists-tables
skills: html-data
---
## Description
Turn the study timetable into an accessible table:

- a `<caption>` reading **Weekly study plan**;
- a `<thead>` row with three column headers (`<th scope="col">`): Day, Topic, Minutes;
- a `<tbody>` with one row per day, where the **day** is a row header (`<th scope="row">`) and topic and minutes are `<td>` cells.

Data: Monday — HTML — 30, Tuesday — CSS — 45, Wednesday — JavaScript — 40.

## Objective
Mark up tabular data with headers and a caption.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Timetable</title></head>
<body>
  <p>Monday: HTML, 30 minutes</p>
  <p>Tuesday: CSS, 45 minutes</p>
  <p>Wednesday: JavaScript, 40 minutes</p>
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Timetable</title></head>
<body>
  <table>
    <caption>Weekly study plan</caption>
    <thead>
      <tr><th scope="col">Day</th><th scope="col">Topic</th><th scope="col">Minutes</th></tr>
    </thead>
    <tbody>
      <tr><th scope="row">Monday</th><td>HTML</td><td>30</td></tr>
      <tr><th scope="row">Tuesday</th><td>CSS</td><td>45</td></tr>
      <tr><th scope="row">Wednesday</th><td>JavaScript</td><td>40</td></tr>
    </tbody>
  </table>
</body>
</html>
```

## Explanation
Column headers in `<thead>` and row headers with `scope="row"` let screen readers announce each cell with its headers, e.g. "Tuesday, Minutes, 45".

## Hints
1. Structure: `table > caption + thead + tbody`, rows are `<tr>`.
2. Column headers: `<th scope="col">`; the first cell of each body row: `<th scope="row">`.
3. Remaining cells are `<td>`.

## Tests
```test name="Caption"
document.querySelector("table > caption")?.textContent.trim() === "Weekly study plan"
```
```test name="Three column headers"
document.querySelectorAll('thead th[scope="col"]').length === 3
```
```test name="Day row headers"
Array.from(document.querySelectorAll('tbody th[scope="row"]')).map(th => th.textContent.trim()).join() === "Monday,Tuesday,Wednesday"
```
```test name="Data cells"
document.querySelectorAll("tbody td").length === 6 && document.querySelector("tbody tr:nth-child(2) td:last-child").textContent.trim() === "45"
```
