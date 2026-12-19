---
id: tw-ex-badge
title: Status badges
kind: write
difficulty: beginner
runtime: web
lesson: tw-utilities
skills: tw-utilities
---
## Description
Style the three `<span>` badges using only Tailwind classes:

- all badges: `rounded-full`, horizontal padding `px-3`, vertical padding `py-1`, small text `text-sm`, `font-semibold`;
- `#ok`: green background `bg-green-100` and text `text-green-800`;
- `#warn`: `bg-amber-100` and `text-amber-800`;
- `#error`: `bg-red-100` and `text-red-800`.

## Objective
Combine spacing, typography, color and border-radius utilities.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://tailwind.js"></script>
</head>
<body class="p-8">
  <span id="ok">Online</span>
  <span id="warn">Degraded</span>
  <span id="error">Offline</span>
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://tailwind.js"></script>
</head>
<body class="p-8">
  <span id="ok" class="rounded-full bg-green-100 px-3 py-1 text-sm font-semibold text-green-800">Online</span>
  <span id="warn" class="rounded-full bg-amber-100 px-3 py-1 text-sm font-semibold text-amber-800">Degraded</span>
  <span id="error" class="rounded-full bg-red-100 px-3 py-1 text-sm font-semibold text-red-800">Offline</span>
</body>
</html>
```

## Explanation
The shared utilities give every badge the same pill shape and type; only the color pair changes. The tests check the CSS that Tailwind actually generated, not just the class names.

## Hints
1. Start with `class="rounded-full px-3 py-1 text-sm font-semibold"` on each badge.
2. Add one background and one text color per badge.
3. Shade 100 for backgrounds and 800 for text keeps enough contrast.

## Tests
```test name="Pill shape and padding"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle();
  const s = getComputedStyle(document.getElementById("ok"));
  return parseFloat(s.paddingLeft) === 12 && parseFloat(s.paddingTop) === 4 && parseFloat(s.borderTopLeftRadius) > 100 && s.fontWeight === "600";
})()
```
```test name="Three different color pairs"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle();
  const ids = ["ok", "warn", "error"].map(id => getComputedStyle(document.getElementById(id)));
  const backgrounds = new Set(ids.map(s => s.backgroundColor));
  return backgrounds.size === 3 && ids.every(s => s.backgroundColor !== "rgba(0, 0, 0, 0)" && s.color !== "rgb(0, 0, 0)");
})()
```
```test name="Uses the requested palette" hidden
["ok:green", "warn:amber", "error:red"].every(pair => { const [id, color] = pair.split(":"); const c = document.getElementById(id).className; return c.includes("bg-" + color + "-100") && c.includes("text-" + color + "-800"); })
```
