---
id: rust-ex-shapes
title: Shapes with enums
kind: write
difficulty: intermediate
runtime: rust
lesson: rust-enums
skills: rust-enums
---
## Description
Complete the `Shape` enum methods:

- `area(&self) -> f64`: circle `π r²` (use `std::f64::consts::PI`), rectangle `w × h`, triangle with base `b` and height `h` → `b × h / 2`.
- `name(&self) -> &'static str`: `"circle"`, `"rectangle"` or `"triangle"`.

The tests print areas with two decimals.

## Objective
Match on enum variants and destructure their data.

## Starter
```rust
enum Shape {
    Circle { r: f64 },
    Rectangle { w: f64, h: f64 },
    Triangle { base: f64, height: f64 },
}

impl Shape {
    fn area(&self) -> f64 {
        0.0
    }
    fn name(&self) -> &'static str {
        "shape"
    }
}
```

## Solution
```rust
use std::f64::consts::PI;

enum Shape {
    Circle { r: f64 },
    Rectangle { w: f64, h: f64 },
    Triangle { base: f64, height: f64 },
}

impl Shape {
    fn area(&self) -> f64 {
        match self {
            Shape::Circle { r } => PI * r * r,
            Shape::Rectangle { w, h } => w * h,
            Shape::Triangle { base, height } => base * height / 2.0,
        }
    }
    fn name(&self) -> &'static str {
        match self {
            Shape::Circle { .. } => "circle",
            Shape::Rectangle { .. } => "rectangle",
            Shape::Triangle { .. } => "triangle",
        }
    }
}
```

## Explanation
Each match arm destructures exactly the fields its variant has. `{ .. }` ignores fields you don't need.

## Hints
1. `match self { Shape::Circle { r } => ..., ... }`.
2. Inside the arm, `r` is a `&f64`; arithmetic works on references to numbers.
3. Use `{ .. }` in `name` to ignore the fields.

## Tests
```test name="Areas"
@@append
fn main() {
    let shapes = [Shape::Circle { r: 1.0 }, Shape::Rectangle { w: 2.0, h: 3.5 }, Shape::Triangle { base: 4.0, height: 3.0 }];
    for s in &shapes {
        println!("{} {:.2}", s.name(), s.area());
    }
}
@@expect
circle 3.14
rectangle 7.00
triangle 6.00
```
