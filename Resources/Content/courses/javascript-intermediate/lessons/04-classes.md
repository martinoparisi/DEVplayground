## Private fields

Class fields prefixed with `#` are truly private: code outside the class body cannot read or write them. This lets a class protect its invariants:

```javascript
class Counter {
  #count = 0;
  increment() {
    this.#count++;
    return this;
  }
  get value() {
    return this.#count;
  }
}

const c = new Counter();
c.increment().increment();
console.log(c.value, Object.keys(c), "#count" in c);
```

Returning `this` makes methods **chainable**. `Object.keys` shows nothing: the private field is not a normal property.

## Getters, setters and validation

A getter computes a value when read; a setter runs when assigned — a good place for validation:

```javascript
class Temperature {
  #celsius;
  constructor(celsius) {
    this.celsius = celsius;
  }
  get celsius() {
    return this.#celsius;
  }
  set celsius(value) {
    if (typeof value !== "number" || value < -273.15) throw new RangeError(`invalid temperature: ${value}`);
    this.#celsius = value;
  }
  get fahrenheit() {
    return this.#celsius * 9 / 5 + 32;
  }
}

const t = new Temperature(20);
t.celsius = 25;
console.log(t.celsius, t.fahrenheit);
try {
  t.celsius = -300;
} catch (err) {
  console.log(err.name, err.message);
}
```

## Static members and inheritance

`static` members belong to the class, not to instances — useful for factory methods and shared constants. `extends` creates a subclass; `super` calls the parent's constructor or methods:

```javascript
class Shape {
  static count = 0;
  constructor(name) {
    this.name = name;
    Shape.count++;
  }
  area() {
    return 0;
  }
  describe() {
    return `${this.name} with area ${this.area().toFixed(2)}`;
  }
}

class Circle extends Shape {
  constructor(radius) {
    super("circle");
    this.radius = radius;
  }
  area() {
    return Math.PI * this.radius ** 2;
  }
  static unit() {
    return new Circle(1);
  }
}

const shapes = [new Circle(2), Circle.unit(), new Shape("point")];
shapes.forEach(s => console.log(s.describe()));
console.log(Shape.count, shapes[0] instanceof Shape, shapes[2] instanceof Circle);
```

`describe` is defined once in `Shape` but calls the subclass's `area`: that is **polymorphism**.

```quiz id=js2-class-q1 type=predict skill=js2-classes
? What does this print?
~~~
class A {
  hello() { return "A"; }
  greet() { return "I am " + this.hello(); }
}
class B extends A {
  hello() { return "B+" + super.hello(); }
}
console.log(new B().greet());
~~~
= I am B+A
> `greet` is inherited, but `this.hello()` finds B's override, which calls the parent version with `super.hello()`.
```

```quiz id=js2-class-q2 type=truefalse skill=js2-classes
? Outside the class, `account.#balance` returns `undefined` when the field is private.
= false
> Accessing a private field outside the class body is a **SyntaxError**: the code doesn't even run.
```

```quiz id=js2-class-q3 type=single skill=js2-classes
? Where should a method that creates a `Circle` from a diameter live?
- In every instance, as a normal method
+ As a `static` method on the class: `Circle.fromDiameter(d)`
- In a private field
- In a getter
> Factories don't need an existing instance, so they are static members called on the class itself.
```

```exercise
js2-ex-bank
```

> [!SUMMARY]
> - `#field` is private to the class body.
> - `get`/`set` turn methods into properties; setters validate.
> - `static` members live on the class; `extends` + `super` build subclasses.
> - Overridden methods are found through `this`, so parent code calls the subclass version.
