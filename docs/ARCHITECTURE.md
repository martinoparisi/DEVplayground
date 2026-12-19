# Architecture

## Layers

```
Sources/
  Core/                 pure logic — no SwiftUI; compiled into the app AND directly into the test bundle
    Domain/             Technology, Course, Lesson (blocks, questions), Exercise, profile/settings, Snippet
    Content/            MarkdownParser, ExerciseParser, ContentLoader + ContentValidator, ContentLibrary, SearchIndex
    Persistence/        SQLite wrapper, AppDatabase (migrations), repositories, BackupService
    Runtime/            LanguageRuntime protocol, ProcessRunner, CommandRuntime + RuntimeCatalog, RuntimeRegistry,
                        SQLEngine + SQLiteRuntime, DiagnosticParser, ErrorExplainer, ToolLocator,
                        Docker (optional container backend), ServerSQL (PostgreSQL/MySQL containers, SQL splitter),
                        ConfigRuntime (YAML/Dockerfile checker), PracticeServer (local REST/GraphQL/WebSocket),
                        PythonPacks (+ Kotlin compiler download), PseudoTerminal, CodeFormatter
    Security/           SandboxPolicy (Seatbelt profile + rlimits)
    Exercises/          ExerciseEvaluator (process, SQL on SQLite/servers, config), WebExerciseEvaluator (WebKit),
                        WebLibraries (dplib:// offline libraries), OutputMatcher
    Learning/           SpacedRepetition (SM-2), MasteryCalculator, StreakCalculator, Recommender
    Simulation/         GitSimulator + missions
  App/                  SwiftUI
    AppModel(+Learning) root @Observable state: database, content, runtimes, settings, profile, navigation
    StudyTimer          real study time (visible screen + active app + recent interaction)
    DesignSystem/       Theme (spacing, radii, palette), components, Markdown rendering, native highlighter
    Editor/             CodeEditor (CodeMirror 6 in WKWebView), CodeBlockView
    Features/           one folder per section (Home, Explore, Courses, Lesson, Exercise, Practice, Projects,
                        Playground, Library, Review, Statistics, Settings, Search, Onboarding, Root, Shared)
Resources/
  Content/              technologies.json + courses/<course>/{course.json, lessons/*.md, exercises/*.md, projects/*.json}
  Datasets/             shop.sql, school.sql
  Editor/               editor.html + editor.js + lazy formatter.js (Prettier, sql-formatter), built from EditorBundle/
  Terminal/             xterm.js front end for the pseudo-terminal
  WebLibs/              React, React Native for Web, Sucrase JSX runner, graphql-js, Tailwind browser build
  Localizable.xcstrings Italian UI strings (views use string literals; computed titles go through `L()`)
Tests/                  Swift Testing suites
UITests/                XCUITest smoke tests (separate scheme)
Tools/                  make-icon.swift, make-dmg.sh
```

## Key decisions

| Decision | Why |
|----------|-----|
| **Core compiled into the test target** (no host app, no framework) | Tests never launch the UI or touch real user data, and internal access works without `public` boilerplate. |
| **SQLite via the C API**, not SwiftData | Explicit, versioned migrations (`PRAGMA user_version`), consistent online backup (`sqlite3_backup`), portable JSON export, and the same engine powers the SQL playground. Data volumes are tiny, so synchronous calls behind a lock are fine. |
| **CodeMirror 6 in WKWebView** for editable code, a **native highlighter** for read-only code | A professional editor (search/replace, folding, bracket matching, autocomplete, lint markers, per-document undo) without a web view for every static snippet. The bundle is local and offline; the page has a strict CSP. |
| **Data-driven runtimes** (`RuntimeCatalog`) | Adding a language = one `CommandRuntime` value (toolchain candidates, compile/run steps). No switch statements across the app. |
| **`posix_spawn` instead of `Process`** | A dedicated process group per run, so timeouts and Stop kill the whole tree; precise control over fds and signals. |
| **Content as Markdown + JSON** with custom fences | Authorable in any editor, diff-friendly, validated on load and by tests. |
| **Skill scores derived from activity** | Lessons (20%), latest knowledge-check answers (35%), exercises passed (45%) — no arbitrary or fake numbers. |
| **Swift 6 strict concurrency** | UI state is `@MainActor @Observable`; runtimes/parsers are `Sendable` value types or explicitly synchronised classes. |

| **Optional backends behind the same protocol** | Docker variants, database servers, Python packs and the config checker are all `LanguageRuntime`s with availability states (`dockerNotRunning`, `imageMissing`…), so lessons, exercises and the UI treat them uniformly and explain what is missing. |
| **A local practice server** | REST, GraphQL and WebSocket lessons work offline and deterministically; the sandbox opens exactly its two ports. |
| **Server SQL through official clients** | `docker exec psql/mysql` avoids bundling client libraries; a dialect-aware splitter sends statements one by one with markers, so results map to statements and client meta-commands never reach the shell. |

## Execution flow

`CodeRunner` (UI) → `RuntimeRegistry.execute` → `CommandRuntime.execute`:

1. Resolve the toolchain (cached; Xcode tools via `xcrun --find`, never the `/usr/bin` shims).
2. Write the files into a fresh `ExecutionWorkspace` (real path, `0700`, names validated against `..`/absolute paths).
3. For each step (compile, run): wrap with `SandboxPolicy` → `/bin/sh -c 'ulimit …; exec "$@"' sandbox-exec -p <profile> tool args`.
4. `ProcessRunner` spawns it in its own process group, streams stdout/stderr (UTF-8 safe), feeds stdin (or an interactive `InputChannel`), and a watchdog enforces wall time, memory (sum of `ri_phys_footprint` over the group) and output size.
5. Outputs are cleaned of temp paths, diagnostics parsed (clang/swiftc/javac/go/rustc/Python/Node/Deno formats), the workspace deleted.

Container variants replace step 3 with `docker run -d` (hardened flags, workspace mounted at `/work`) + `docker exec` per step + `docker rm -f`.

Exercises use the same path through `ExerciseEvaluator`; SQL exercises compare result sets from fresh in-memory SQLite databases or scratch `dp_tmp_*` server databases; configuration exercises parse YAML/Dockerfiles and evaluate path assertions and patterns; web exercises evaluate JavaScript assertions in an offscreen WKWebView (with an 8-second limit per check and navigation locked to the page under test).

## Persistence schema (v1)

`preferences` (JSON key/values: settings, profile, playground state) · `lesson_progress` · `question_attempts` · `exercise_attempts` · `exercise_state` · `activity` · `study_sessions` · `review_items` · `review_log` · `snippets` · `project_progress`.

Migrations are append-only SQL strings in `AppDatabase.migrations`; opening a database written by a newer version is refused rather than corrupted.
