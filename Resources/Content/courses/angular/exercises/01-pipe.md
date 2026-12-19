---
id: ng-ex-pipe
title: A relative time pipe
kind: write
difficulty: beginner
runtime: typescript
lesson: ng-components
skills: ng-components
---
## Description
Implement the `transform(value: Date, now: Date): string` method of `TimeAgoPipe` (in Angular, the template would use `{{ post.date | timeAgo }}`):

| Difference | Output |
|------------|--------|
| under 60 seconds | `just now` |
| under 60 minutes | `N minute(s) ago` |
| under 24 hours | `N hour(s) ago` |
| otherwise | `N day(s) ago` |

Use the singular when N is 1 (`1 minute ago`). Dates in the future return `in the future`.

## Objective
Write a pure, testable class method like Angular pipes.

## Starter
```typescript
class TimeAgoPipe {
  transform(value: Date, now: Date): string {
    return value.toISOString();
  }
}
```

## Solution
```typescript
class TimeAgoPipe {
  transform(value: Date, now: Date): string {
    const seconds = Math.floor((now.getTime() - value.getTime()) / 1000);
    if (seconds < 0) return "in the future";
    if (seconds < 60) return "just now";
    const units: [number, string][] = [[86400, "day"], [3600, "hour"], [60, "minute"]];
    for (const [size, name] of units) {
      if (seconds >= size) {
        const n = Math.floor(seconds / size);
        return `${n} ${name}${n === 1 ? "" : "s"} ago`;
      }
    }
    return "just now";
  }
}
```

## Explanation
The difference in seconds is compared with the largest unit first. Because `transform` depends only on its arguments, it's a *pure* pipe: Angular can cache its output until the inputs change.

## Hints
1. Compute `seconds = Math.floor((now.getTime() - value.getTime()) / 1000)`.
2. Check the units from largest (day) to smallest (minute).
3. Add `"s"` only when the number isn't 1.

## Tests
```test name="Ranges"
@@append
const pipe = new TimeAgoPipe();
const now = new Date("2026-11-22T12:00:00Z");
const ago = (s: number) => pipe.transform(new Date(now.getTime() - s * 1000), now);
console.log([ago(5), ago(60), ago(150), ago(3600), ago(7200 + 59), ago(86400 * 3), ago(-10)].join(" | "));
@@expect
just now | 1 minute ago | 2 minutes ago | 1 hour ago | 2 hours ago | 3 days ago | in the future
```
