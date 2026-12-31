---
id: el-ex-window-state
title: Restore window bounds
kind: write
difficulty: beginner
runtime: node
lesson: el-architecture
skills: el-architecture
---
## Description
Apps remember where their window was. Write `restoreBounds(saved, displays)`:

- `saved` is `{ x, y, width, height }` from the last session, or `null`;
- `displays` is a list of screen work areas `{ x, y, width, height }` (the first is the primary one);
- if `saved` is `null`, or the saved window's **center** is not inside any display, return a 1000×700 window centered on the primary display (rounded down);
- otherwise return `saved`, but shrink width/height so they don't exceed the display that contains the center (keep x/y).

## Objective
Write main-process logic that is independent of Electron and easy to test.

## Starter
```javascript
function restoreBounds(saved, displays) {
  return saved;
}
```

## Solution
```javascript
function restoreBounds(saved, displays) {
  const primary = displays[0];
  const centered = () => {
    const width = Math.min(1000, primary.width), height = Math.min(700, primary.height);
    return { x: primary.x + Math.floor((primary.width - width) / 2), y: primary.y + Math.floor((primary.height - height) / 2), width, height };
  };
  if (!saved) return centered();
  const cx = saved.x + saved.width / 2, cy = saved.y + saved.height / 2;
  const display = displays.find(d => cx >= d.x && cx < d.x + d.width && cy >= d.y && cy < d.y + d.height);
  if (!display) return centered();
  return { x: saved.x, y: saved.y, width: Math.min(saved.width, display.width), height: Math.min(saved.height, display.height) };
}
```

## Explanation
Checking the window's center (not its corner) tolerates windows slightly off-screen while catching windows left on a monitor that is no longer connected. Falling back to a centered default keeps the app usable.

## Hints
1. Compute the center: `x + width / 2`, `y + height / 2`.
2. Find the display containing it with `Array.prototype.find`.
3. Center the default window with `Math.floor((display.width - width) / 2)`.

## Tests
```test name="Restore or recenter"
@@append
const displays = [{ x: 0, y: 0, width: 1440, height: 900 }, { x: 1440, y: 0, width: 1920, height: 1080 }];
console.log(JSON.stringify(restoreBounds(null, displays)));
console.log(JSON.stringify(restoreBounds({ x: 1600, y: 100, width: 800, height: 600 }, displays)));
console.log(JSON.stringify(restoreBounds({ x: 4000, y: 100, width: 800, height: 600 }, displays)));
console.log(JSON.stringify(restoreBounds({ x: 10, y: 10, width: 3000, height: 500 }, displays)));
@@expect
{"x":220,"y":100,"width":1000,"height":700}
{"x":1600,"y":100,"width":800,"height":600}
{"x":220,"y":100,"width":1000,"height":700}
{"x":10,"y":10,"width":1920,"height":500}
```
