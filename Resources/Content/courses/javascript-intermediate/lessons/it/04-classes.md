## Campi privati

I campi di classe con il prefisso `#` sono davvero privati: il codice fuori dal corpo della classe non può leggerli né scriverli. Questo permette a una classe di proteggere le sue invarianti:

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

Restituire `this` rende i metodi **concatenabili**. `Object.keys` non mostra nulla: il campo privato non è una proprietà normale.

## Getter, setter e validazione

Un getter calcola un valore quando viene letto; un setter viene eseguito quando si assegna — un buon posto per la validazione:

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

## Membri statici ed ereditarietà

I membri `static` appartengono alla classe, non alle istanze — utili per i metodi fabbrica e le costanti condivise. `extends` crea una sottoclasse; `super` chiama il costruttore o i metodi del genitore:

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

`describe` è definito una volta in `Shape` ma chiama l'`area` della sottoclasse: questo è il **polimorfismo**.

```quiz id=js2-class-q1 type=predict skill=js2-classes
? Che cosa stampa?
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
> `greet` è ereditato, ma `this.hello()` trova la ridefinizione di B, che chiama la versione del genitore con `super.hello()`.
```

```quiz id=js2-class-q2 type=truefalse skill=js2-classes
? Fuori dalla classe, `account.#balance` restituisce `undefined` quando il campo è privato.
= false
> Accedere a un campo privato fuori dal corpo della classe è un **SyntaxError**: il codice non viene nemmeno eseguito.
```

```quiz id=js2-class-q3 type=single skill=js2-classes
? Dove dovrebbe stare un metodo che crea un `Circle` a partire dal diametro?
- In ogni istanza, come metodo normale
+ Come metodo `static` della classe: `Circle.fromDiameter(d)`
- In un campo privato
- In un getter
> Le fabbriche non hanno bisogno di un'istanza esistente, quindi sono membri statici chiamati sulla classe stessa.
```

```exercise
js2-ex-bank
```

> [!SUMMARY]
> - `#campo` è privato al corpo della classe.
> - `get`/`set` trasformano i metodi in proprietà; i setter validano.
> - I membri `static` vivono sulla classe; `extends` + `super` costruiscono sottoclassi.
> - I metodi ridefiniti vengono trovati attraverso `this`, quindi il codice del genitore chiama la versione della sottoclasse.
