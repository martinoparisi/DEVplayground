# Content format

A **content source** is a folder with an optional `technologies.json` and a `courses/` directory. The app loads the built-in source (`Resources/Content`) plus every folder in `~/Library/Application Support/Dev Playground/ContentPacks/`.

```
technologies.json
courses/
  my-course/
    course.json
    lessons/01-first.md
    exercises/01-hello.md
    projects/my-project.json      (optional)
```

## technologies.json

An array of objects:

```json
{
  "id": "elixir", "name": "Elixir", "category": "language", "symbol": "drop",
  "summary": "…", "difficulty": "intermediate", "estimatedHours": 30,
  "prerequisites": ["fundamentals"], "related": ["erlang"],
  "objectives": ["…"], "completionCriteria": ["…"],
  "runtimes": ["elixir"], "exerciseKinds": ["write"],
  "resources": [{"title": "Official guide", "url": "https://…"}],
  "outline": [{"title": "Basics", "topics": ["…"]}]
}
```

`category`: `language`, `web`, `backend`, `app-development`, `database`, `data-ai`, `tooling`. `symbol` is an SF Symbol name. `runtimes` must name a runtime from `RuntimeCatalog` (or `web`): `python`, `python-data`, `python-torch`, `node`, `typescript`, `c`, `cpp`, `swift`, `java`, `kotlin`, `go`, `rust`, `php`, `bash`, `asm`, `sqlite`, `postgres`, `mysql`, `config`. A technology with no course shows its `outline` as "Outline only".

## course.json

```json
{
  "id": "elixir-basics", "technology": "elixir", "title": "Elixir Basics",
  "summary": "…", "level": "beginner", "status": "complete",
  "skills": [{"id": "ex-pattern", "name": "Pattern matching"}],
  "modules": [{
    "id": "ex-m1", "title": "First steps", "summary": "…",
    "lessons": [{"id": "ex-intro", "title": "…", "file": "lessons/01-intro.md", "minutes": 15,
                 "skills": ["ex-pattern"], "objectives": ["…"]}]
  }],
  "flashcards": [{"id": "ex-fc-1", "lesson": "ex-intro", "front": "…", "back": "…"}]
}
```

`status`: `complete`, `in-progress` or `outline` — shown honestly in the UI.

## Lessons (Markdown)

Standard Markdown blocks: `#` headings, paragraphs, `-`/`1.` lists, `|` tables, `---`, and inline `**bold**`, `*italic*`, `` `code` ``, `[links](url)`.

Fenced code:

| Fence | Meaning |
|-------|---------|
| ```` ```python ```` | Highlighted; **Try it** runs it (any language with a runtime) |
| ```` ```python norun ```` | Display only |
| ```` ```python error ```` | Runnable, intentionally fails (tests expect failure) |
| ```` ```python stdin="Ada\n42" ```` | Input used when tests run the example |
| ```` ```sql dataset=shop ```` | Runs against `Resources/Datasets/shop.sql` (`shop.postgres.sql` / `shop.mysql.sql` for those dialects when present) |
| ```` ```postgresql ```` / ```` ```mysql ```` | Runs on the PostgreSQL / MySQL container (fresh database per run) |
| ```` ```python runtime=python-data ```` | Overrides the runtime (here: Python with NumPy/pandas/Matplotlib); PNG files the program writes are shown under the output |
| ```` ```yaml ```` / ```` ```dockerfile ```` | Checked by the built-in configuration checker (parsed structure or errors) |
| ```` ```html ```` | **Preview** renders it in WebKit; `<script src="dplib://react.js">` etc. load the offline libraries |

Callouts: `> [!TIP] Optional title` followed by `> …` lines. Kinds: `NOTE`, `TIP`, `WARNING`, `MISTAKE`, `SUMMARY`, `DETAILS` (collapsible), `DEFINITION`, `PRACTICE`.

Knowledge checks:

````
```quiz id=unique-id type=single skill=skill-id
? Question text (inline Markdown)
~~~
optional code shown with the question
~~~
- wrong option
+ correct option
> Explanation shown after answering.
```
````

`type`: `single`, `multiple` (several `+`), `truefalse` (`= true` / `= false`), `predict` and `fill` (`= answer` lines; consecutive `=` lines form one multi-line answer, `== alt` adds an alternative). Free-text answers are compared ignoring repeated spaces and leading/trailing blank lines. Every lesson needs at least one check.

Embed an exercise card:

````
```exercise
exercise-id
```
````

## Exercises (Markdown)

```
---
id: ex-hello
title: Hello
kind: write            # write | complete | fix | refactor | debug | project
difficulty: beginner
runtime: python        # any runtime id (python, node, go, postgres, config…) or web
lesson: ex-intro       # optional
skills: ex-pattern
dataset: shop          # SQL runtimes only
ordered: true          # SQL runtimes only: row order matters
project: my-project    # project milestones only
---
## Description      (Markdown)
## Objective
## Starter          one fence per file; add file=name.ext for multiple files
## Solution
## Explanation
## Hints            numbered list — shown progressively
## Tests
## Checks           "- require `regex` message" / "- forbid `regex` message"
```

Test fences:

````
```test name="Adds numbers" hidden
@@stdin
2 3
@@append
print(add(2, 3))
@@expect
5
@@contains
substring that must appear
```
````

- Process runtimes: `@@append` code is appended to the entry file for that test; stdout is compared with `@@expect` ignoring trailing spaces.
- `sqlite`, `postgres`, `mysql`: an empty body compares the learner's last result set with the solution's; `@@query` (or a plain body) runs a verification query on both databases after the scripts.
- `web`: the body is JavaScript evaluated in the loaded page; truthy = pass. Statements are allowed and a returned promise is awaited (use an async IIFE for `await`); each check must finish within 8 seconds, and navigation away from the page is blocked.
- `config`: `@@match` / `@@nomatch` lines are regular expressions the file must (not) match; `@@yaml` lines are assertions on the parsed YAML — `path == value`, `path != value`, `path ~ regex`, `path exists`, `path missing`, `path count N`, with paths like `spec.template.spec.containers[0].image` and `doc[1] …` for multi-document files.

Process exercises can reach the local **practice server** through `PRACTICE_API` (REST: `/users`, `/todos`, `/posts`, `/comments` with filtering, `_sort`, `_limit`/`_page`; `/secure` with `Bearer letmein`; `/echo`, `/status/<code>`, `/delay/<ms>`, `/graphql`) and `PRACTICE_WS` (broadcast WebSocket; `/time`, `/clients`, and JSON messages with `delayMs`). Its data is reset before every test. Web pages get the same values as `window.PRACTICE_API` / `window.PRACTICE_WS`.

## Projects

```json
{"id": "my-project", "title": "…", "technology": "python", "level": "beginner", "summary": "…",
 "objectives": ["…"], "requirements": ["…"], "milestones": ["ms-1", "ms-2"], "review": ["…"], "skills": ["…"]}
```

Each milestone is an exercise with `project:`; the learner's code carries over, and the next milestone unlocks when the previous one passes.

## Validation

On load (and in the test suite) the validator reports duplicate IDs, unknown prerequisites/related technologies/skills/lessons/exercises/projects, unsupported runtimes, quizzes without correct answers, exercises without tests or solutions, and invalid check patterns. See **Settings › Data › Validation report**.

## Translations

Course text can be translated without touching the original files. When the interface language is, say, Italian (`it`), the loader looks for these files next to the originals and uses them where they exist; everything else stays in English.

| File | Contains |
|------|----------|
| `courses/<course>/course.it.json` | `title`, `summary`, and by id: `modules` (title, summary), `lessons` (title, objectives), `skills` (name), `flashcards` (front, back) |
| `courses/<course>/lessons/it/<file>.md` | the whole lesson, translated |
| `courses/<course>/exercises/it/<file>.md` | front matter `id` and `title`, then `## Description`, `## Objective`, `## Explanation`, `## Hints`, `## Test names` (lists in the original order) |
| `courses/<course>/projects/it/<file>.json` | `title`, `summary`, `objectives`, `requirements`, `review` |
| `technologies.it.json` | by technology id: `name`, `summary`, `objectives`, `completionCriteria`, `outline` |

Code, quiz answers, ids, starters, solutions and tests always come from the original, so a translation can't change what runs or how it is graded. A translated lesson must keep **identical** code blocks, quiz ids, answers, option count and order, and exercise embeds: `ContentTests.translationsMatchTheOriginals` fails otherwise. Unknown ids in `course.it.json` and a wrong number of test names are reported as content errors.

All built-in content is translated into Italian, and the same test fails when a lesson, exercise, course, project or technology has no Italian version: new content ships with its `it` files.
