---
id: el-ex-semver
title: Update check with semver
kind: write
difficulty: intermediate
runtime: node
lesson: el-shipping
skills: el-shipping
---
## Description
Write `compareVersions(a, b)` returning `-1`, `0` or `1` for semantic versions like `1.4.2`, `v2.0.0` or `2.0.0-beta.3`:

- compare MAJOR, MINOR, PATCH numerically;
- a version **with** a pre-release tag is lower than the same version without one (`2.0.0-rc.1 < 2.0.0`);
- two pre-release tags compare part by part (split on `.`): numeric parts numerically, text parts alphabetically, numbers lower than text.

Then write `latestUpdate(current, releases, allowPrerelease = false)` returning the newest release newer than `current` (skipping pre-releases unless allowed), or `null`.

## Objective
Implement correct version ordering for an auto-updater.

## Starter
```javascript
function compareVersions(a, b) {
  return a < b ? -1 : a > b ? 1 : 0;
}

function latestUpdate(current, releases, allowPrerelease = false) {
  return releases.find(r => r > current) ?? null;
}
```

## Solution
```javascript
function parse(version) {
  const [core, pre] = version.replace(/^v/, "").split("-", 2);
  return { numbers: core.split(".").map(Number), pre: pre ? pre.split(".") : [] };
}

function comparePart(x, y) {
  const nx = /^\d+$/.test(x), ny = /^\d+$/.test(y);
  if (nx && ny) return Math.sign(Number(x) - Number(y));
  if (nx !== ny) return nx ? -1 : 1;
  return x < y ? -1 : x > y ? 1 : 0;
}

function compareVersions(a, b) {
  const va = parse(a), vb = parse(b);
  for (let i = 0; i < 3; i++) {
    if (va.numbers[i] !== vb.numbers[i]) return va.numbers[i] > vb.numbers[i] ? 1 : -1;
  }
  if (!va.pre.length || !vb.pre.length) return va.pre.length === vb.pre.length ? 0 : va.pre.length ? -1 : 1;
  for (let i = 0; i < Math.max(va.pre.length, vb.pre.length); i++) {
    if (va.pre[i] === undefined) return -1;
    if (vb.pre[i] === undefined) return 1;
    const c = comparePart(va.pre[i], vb.pre[i]);
    if (c !== 0) return c;
  }
  return 0;
}

function latestUpdate(current, releases, allowPrerelease = false) {
  const candidates = releases
    .filter(r => allowPrerelease || !r.includes("-"))
    .filter(r => compareVersions(r, current) > 0)
    .sort(compareVersions);
  return candidates.at(-1) ?? null;
}
```

## Explanation
The numeric core decides first. Only when it's equal do pre-release tags matter: none beats any, otherwise they're compared field by field following the SemVer rules. Sorting with the comparator and taking the last element gives the newest eligible release.

## Hints
1. Strip a leading `v`, split the core from the pre-release at the first `-`.
2. Compare the three numbers; then handle "has pre-release vs not".
3. Compare pre-release identifiers part by part (numbers before text).

## Tests
```test name="Ordering"
@@append
const pairs = [["1.10.0", "1.9.0"], ["v2.0.0", "2.0.0"], ["2.0.0-rc.1", "2.0.0"], ["2.0.0-beta.2", "2.0.0-beta.11"], ["2.0.0-beta", "2.0.0-alpha.5"], ["1.0.0-1", "1.0.0-a"], ["1.0.0-a.1", "1.0.0-a"]];
console.log(pairs.map(([a, b]) => compareVersions(a, b)).join(" "));
@@expect
1 0 -1 -1 1 -1 1
```
```test name="Latest update"
@@append
const releases = ["1.2.0", "1.10.1", "1.9.9", "2.0.0-beta.1", "1.10.0"];
console.log(latestUpdate("1.9.9", releases), latestUpdate("1.10.1", releases), latestUpdate("1.10.1", releases, true));
@@expect
1.10.1 null 2.0.0-beta.1
```
