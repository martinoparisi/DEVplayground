## One thread, many tasks

JavaScript runs your code on **one thread**. It can still wait for timers, network and files without freezing because waiting happens outside your code: when something finishes, a callback is put in a **queue**, and the **event loop** runs it once the call stack is empty.

There are two queues that matter:

- the **task queue** (macrotasks): timers (`setTimeout`), I/O, events;
- the **microtask queue**: promise reactions (`.then`, code after `await`) and `queueMicrotask`.

After each task, the engine runs **all** pending microtasks before taking the next task.

```javascript
console.log("1: script start");

setTimeout(() => console.log("5: timeout"), 0);

Promise.resolve().then(() => console.log("3: promise"));
queueMicrotask(() => console.log("4: microtask"));

console.log("2: script end");
```

Synchronous code finishes first (1, 2); then the microtasks (3, 4) in the order they were queued; only then the timer (5), even with a delay of 0.

```quiz id=js2-loop-q1 type=predict skill=js2-event-loop
? What does this print?
~~~
setTimeout(() => console.log("A"), 0);
Promise.resolve().then(() => console.log("B"));
console.log("C");
~~~
= C
= B
= A
> Synchronous code first, then microtasks (the promise), then tasks (the timer).
```

## await and the microtask queue

`await` pauses the async function and schedules the rest of it as a microtask. Code after the call keeps running in the meantime:

```javascript
async function load() {
  console.log("load: before await");
  await null;
  console.log("load: after await");
}

console.log("start");
load();
console.log("end");
```

The function runs synchronously up to its first `await`; the remainder runs after the current synchronous code.

## Blocking the loop

Because there is one thread, a long synchronous computation blocks everything else — timers fire late, a server stops answering, a page stops responding:

```javascript
const start = Date.now();
setTimeout(() => console.log(`timer fired after ${Date.now() - start >= 200 ? "at least 200" : "less than 200"} ms`), 10);

while (Date.now() - start < 200) {
  // busy-wait: nothing else can run
}
console.log("busy loop done");
```

The timer asked for 10 ms but had to wait for the loop to finish.

## From callbacks to promises

Timers use callbacks. Wrapping them in a promise lets you `await` them:

```javascript
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

async function countdown() {
  for (let i = 3; i > 0; i--) {
    console.log(i);
    await sleep(20);
  }
  console.log("go!");
}
countdown();
```

```quiz id=js2-loop-q2 type=predict skill=js2-event-loop
? What does this print?
~~~
async function f() {
  console.log(1);
  await Promise.resolve();
  console.log(3);
}
f();
console.log(2);
~~~
= 1
= 2
= 3
> `f` runs synchronously until `await`, so 1 prints first; the rest of `f` is a microtask that runs after the synchronous `console.log(2)`.
```

```quiz id=js2-loop-q3 type=truefalse skill=js2-event-loop
? `setTimeout(fn, 0)` runs `fn` before any promise callbacks that are already queued.
= false
> Already-queued microtasks (promise callbacks) always run before the next task, and a timer callback is a task.
```

```exercise
js2-ex-timeout
```

> [!SUMMARY]
> - One thread: synchronous code runs to completion, then microtasks, then the next task.
> - Promise callbacks and code after `await` are microtasks; timers and I/O are tasks.
> - Long synchronous work blocks timers and events.
> - `new Promise(resolve => setTimeout(resolve, ms))` turns a timer into something you can await.
