## What a program is

A program is a list of instructions that a computer follows **exactly** and **in order**. The computer does not guess what you meant: if an instruction is ambiguous or misspelled, it stops and tells you.

Python programs are plain text files ending in `.py`. When you run one, a program called the **Python interpreter** reads the file, checks that every line follows Python's grammar, translates it to an internal form called *bytecode*, and then executes the statements from top to bottom.

Here is a complete Python program. Press **Try it** to run it, then change the text and run it again.

```python
print("Hello, world!")
print("I am learning Python.")
```

`print` is a built-in **function**: a named piece of behaviour you can use. The parentheses call it, and whatever you put inside them — here a piece of text — is what it receives. Text in quotes is called a **string**.

> [!NOTE] Where does the output go?
> `print` writes to *standard output* (stdout). In a terminal that is the screen; in Dev Playground it is the console under the editor. Errors go to a separate stream, *standard error*, shown in red.

## Statements run in order

Each line above is a **statement**. Python runs them one after another, so the order of the lines is the order of the output. This idea — *sequence* — is the first of three building blocks of every program. The other two, *selection* (choosing) and *repetition* (looping), come in later lessons.

```python
print("1. Boil water")
print("2. Add pasta")
print("3. Wait 9 minutes")
```

## Comments

A line starting with `#` is a **comment**. Python ignores it completely; it exists for humans. Good comments explain *why* something is done, not *what* the code obviously does.

```python
# Prices include VAT because the shop shows them that way.
print("Total: 12.20")
```

## Printing numbers and calculations

`print` is not limited to text. Numbers are written without quotes, and Python evaluates calculations before printing:

```python
print(7 + 5)
print("7 + 5")
print(2 * 60 * 60, "seconds in two hours")
```

The first line prints `12` because `7 + 5` is a calculation. The second prints the characters `7 + 5` because the quotes make it a string. In the third line, `print` receives two values separated by a comma and prints them with a space in between.

```quiz id=py-intro-q1 type=predict skill=py-basics
? What does this program print?
~~~
print("3 * 4")
print(3 * 4)
~~~
= 3 * 4
= 12
> The first argument is a string, printed as-is. The second is an expression, so Python computes 12 first.
```

## When Python cannot understand you

If a line breaks Python's grammar, the program does not run **at all** — not even the lines before it. This is a `SyntaxError`. Run this example and read the message:

```python error
print("Hello)
print("This line never runs")
```

The message points to the line and roughly the position of the problem: the string starting with `"Hello` never ends, because the closing quote is missing. Fix it by adding `"` before the `)`.

Errors that happen *while* the program is running are different: the lines before the error do run.

```python error
print("Step 1 done")
prnt("Step 2")
```

Here `Step 1 done` is printed, then Python reaches `prnt`, which is not a name it knows, and stops with a `NameError`.

> [!MISTAKE] Typos in names
> `Print`, `prnt` and `print` are three different names. Python is **case-sensitive** and does not autocorrect. When you see `NameError: name '…' is not defined`, compare the spelling character by character.

```quiz id=py-intro-q2 type=single skill=py-basics
? A file contains a valid `print` on line 1 and a missing closing parenthesis on line 2. What happens when you run it?
- Line 1 prints, then Python reports an error on line 2
+ Nothing prints: Python reports a SyntaxError before running anything
- Python skips line 2 and runs the rest
- Python fixes the parenthesis automatically
> Python checks the grammar of the whole file before executing it. A SyntaxError anywhere prevents the program from starting.
```

## In practice

Every Python tool you will build — a script that renames photos, a web server, a data analysis — is still a sequence of statements executed by the interpreter. Getting comfortable with *running*, *reading output* and *reading errors* is the most valuable habit you can build in the first hour.

```exercise
py-ex-hello
```

```quiz id=py-intro-q3 type=truefalse skill=py-basics
? Comments (lines starting with `#`) change how a program behaves.
= false
> The interpreter ignores comments entirely. They are notes for people reading the code.
```

> [!SUMMARY]
> - A Python program is a text file of statements run **top to bottom** by the interpreter.
> - `print(...)` writes values to standard output; text goes in quotes, calculations do not.
> - `#` starts a comment.
> - A `SyntaxError` stops the whole file from running; other errors stop the program at the failing line.
