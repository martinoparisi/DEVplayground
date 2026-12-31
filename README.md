# Dev Playground

A local-first macOS app for learning programming: curated courses for 42 technologies, interactive lessons, knowledge checks, automatically graded exercises, guided projects, a multi-language playground with **real, sandboxed code execution**, spaced repetition and honest progress tracking.

No accounts, no cloud, no AI tutor. Everything lives on your Mac. The interface and all course content follow the macOS language (English or Italian).

## Download

Get the DMG from the [latest release](https://github.com/martinoparisi/DEVplayground/releases/latest), open it and drag **Dev Playground** to Applications.

The app isn't notarized by Apple, so macOS blocks the first launch. Open it once, then go to **System Settings › Privacy & Security** and press **Open Anyway**. Each release lists the DMG's SHA-256, so you can check the download with `shasum -a 256 DevPlayground-*.dmg`.

## Requirements

To use the app: macOS 14 or later. The rest is for building it from source, and for running languages other than the built-in ones.


- macOS 14 Sonoma or later (Apple Silicon or Intel; Release builds are universal)
- Xcode 16+ (developed with Xcode 27 / Swift 6.4) and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
- Optional: language toolchains, Docker, the Python package environment and the Kotlin compiler — see [Runtimes](#runtimes)

## Build and run

```bash
xcodegen generate                       # creates DevPlayground.xcodeproj from project.yml
open DevPlayground.xcodeproj            # then ⌘R in Xcode
# or from the terminal:
xcodebuild -project DevPlayground.xcodeproj -scheme DevPlayground -derivedDataPath build/dd build
open "build/dd/Build/Products/Debug/Dev Playground.app"
```

Tests (core logic, sandbox, runtimes, servers, and the whole curriculum):

```bash
xcodebuild -project DevPlayground.xcodeproj -scheme DevPlayground -derivedDataPath build/dd test
TEST_RUNNER_DP_COURSE=rust-essentials xcodebuild … test -only-testing:DevPlaygroundTests/ContentTests   # one course
TEST_RUNNER_DP_INSTALL_PACKS=1 xcodebuild … test -only-testing:DevPlaygroundTests/PythonPackTests       # downloads packages
xcodebuild -project DevPlayground.xcodeproj -scheme DevPlaygroundUITests -derivedDataPath build/dd test # UI smoke tests
```

The content tests run every exercise's reference solution through the real runtimes (it must pass), check that every starter fails, execute every runnable lesson example, verify every "predict the output" answer against real output, and load every dataset on SQLite, PostgreSQL and MySQL. Tests for runtimes that aren't available are skipped (for example Rust without rustup or Docker).

Release build and DMG: `Tools/make-dmg.sh` (universal Release build in `build/release`, ad-hoc signed DMG in `build/`; set `DEVELOPER_ID` and `NOTARY_PROFILE` to sign with a Developer ID, notarize and staple).

The bundled web assets are committed. To rebuild them: `cd EditorBundle && npm install && npm run build && npm run build:formatter && npm run build:terminal && npm run build:libs && npm run build:notices` (the last one refreshes [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).

### Releasing

1. Set `MARKETING_VERSION` in `project.yml`, add the matching section to [CHANGELOG.md](CHANGELOG.md) and run `xcodegen generate`.
2. Push a tag with the same version: `git tag v0.1.0 && git push origin v0.1.0`.
3. The [Build workflow](.github/workflows/build.yml) builds the DMG and creates a **draft** release with it. Check it and press **Publish**.

## What's inside

| Area | Highlights |
|------|-----------|
| Onboarding | Experience, goals, learning style, daily goal, technologies to learn and already known |
| Home | Continue learning, daily goal & streak, review due, recommendations, active courses, weak skills, projects, activity, stats — configurable |
| Explore | 42 technologies with summary, prerequisites, related techs, objectives, curriculum, runtime status, docs links |
| Courses | 45 complete courses (one per technology, plus Python, JavaScript and SQL Intermediate), **221 lessons, 243 exercises, 8 guided projects** (Python calculator, responsive portfolio, C word index, SQL sales report, Java task CLI, React expense tracker, Go URL-shortener service, machine-learning house prices) |
| Lessons | Rich text, highlighted code with Copy/Save, **Try it** (edit & run in place, HTML/React previews), callouts, tables, knowledge checks (single/multiple choice, true/false, predict the output, fill in the blank), embedded exercises, inspector |
| Exercises | Write / complete / fix / refactor / debug / project kinds, real test cases, hidden tests, code checks, progressive hints, gated solution, attempt history |
| Playground | **Code**: multi-file workspaces, tabs, file explorer, runtime picker, interactive stdin, problems panel, **Terminal** (real shell in the sandbox), **Format**. **Web**: live preview, console, device widths, templates (React, React Native for Web, Tailwind, REST/WebSocket client…). **SQL**: SQLite, PostgreSQL or MySQL, datasets, results grid, schema browser and diagram. **API**: HTTP client and WebSocket tester with examples, history and cURL export. **Git Lab**: simulated repository with commit graph and missions |
| Code Library | Snippets, notes, commands, templates with tags, technology, favourites |
| Review | SM-2 spaced repetition of wrong answers, lesson flashcards and exercises solved with help |
| Progress | Stats, 14-day study chart, activity heatmap, per-skill mastery computed from real activity |
| Search | ⌘K across technologies, courses, lessons, exercises, projects, docs links and the Code Library |
| Settings | Appearance, accessibility, dashboard, reminders, editor, shortcuts, learning profile, runtimes (versions, installs and downloads on request, Docker servers), execution security and limits, backup/restore, JSON export/import, content packs and validation report |

## Runtimes

Code runs with toolchains already installed on the Mac. Dev Playground never installs system software; optional downloads (Docker images, Python packages, the Kotlin compiler) happen only after you confirm them in **Settings › Runtimes**, and go into Docker's storage or Dev Playground's own folder.

| Runtime | Uses | Without it |
|---------|------|-----------|
| Python 3 | Homebrew, `~/.local/bin` (uv), Xcode | `brew install python` |
| Python + NumPy/pandas/Matplotlib/scikit-learn | Dev Playground's environment (uv + Python 3.13) | **Install** button (≈ 250 MB) |
| Python + PyTorch | same environment | **Install** button (≈ 450 MB) |
| JavaScript | `node` (also used for TypeScript without type checking) | `brew install node` |
| TypeScript | `deno` (type-checked) | `brew install deno` |
| C / C++ / Assembly (arm64) | Xcode clang | `xcode-select --install` |
| Swift | Xcode swiftc | `xcode-select --install` |
| Java | JDK 17+ (source launcher) | `brew install openjdk` |
| Kotlin | `kotlinc` + JDK | `brew install kotlin` or **Download** (pinned release, SHA-256 checked) |
| Go / Rust / PHP | local toolchain, else a Docker image | `brew install go php`, rustup, or **Download image** |
| Bash | Homebrew bash or `/bin/bash` | built in |
| SQL | built-in SQLite | — |
| PostgreSQL 16 / MySQL 8.4 | containers managed by Dev Playground | Docker + **Download image** |
| Configuration files | built-in YAML/Dockerfile checker | — |
| Web | built-in WebKit, offline libraries via `dplib://` | — |

Docker means Docker Desktop, OrbStack or Colima, started by you. After installing anything press **Detect again**.

## Adding technologies and courses

Content is data, separate from the app. See [docs/CONTENT.md](docs/CONTENT.md) for the full format.

- **New technology**: add an entry to `Resources/Content/technologies.json` (or to a content pack).
- **New course**: create `courses/<course>/course.json`, lesson Markdown files and exercise Markdown files (and `projects/*.json` for guided projects).
- **Content packs** (no rebuild needed): put a folder with the same structure in `~/Library/Application Support/Dev Playground/ContentPacks/<pack>/` and press **Settings › Data › Reload Content**. The validation report lists broken references, missing tests and other problems.

## Data

`~/Library/Application Support/Dev Playground/`:

- `DevPlayground.sqlite` — progress, answers, attempts, reviews, study time, settings, profile, Code Library (versioned schema with migrations)
- `Workspaces/`, `Web Projects/`, `SQL Databases/` — playground files
- `Environments/` — optional Python packages and Kotlin compiler
- `ContentPacks/` — your own courses
- `Backups/` — automatic copies taken before a restore, an import or a progress reset (the 10 most recent)

PostgreSQL/MySQL data lives in the Docker volumes `devplayground-postgres-data` and `devplayground-mysql-data`. Backup/restore (binary) and JSON export/import live in **Settings › Data**.

## Security

Sandboxed execution by default: no network (except the local practice server), no access to your home folder, writes only in a throwaway directory, time/memory/output limits. Docker-backed runs add container isolation. Host execution requires explicit consent. Details and limits: [docs/SECURITY.md](docs/SECURITY.md).

## Developer launch arguments

For inspecting screens against a throwaway data folder (never your real data):

```bash
"Dev Playground.app/Contents/MacOS/Dev Playground" -DPDataDirectory /tmp/dp \
  -DPProfile python,sql -DPOpen lesson:py-intro      # also course:, exercise:, technology:, project:, section:<name>
  # -playground.mode "Git Lab" -DPAction git-demo   |  -DPAction sql-demo  |  -DPAction run
```

More: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) · [docs/ROADMAP.md](docs/ROADMAP.md)

## License

[PolyForm Noncommercial 1.0.0](LICENSE.md): you can use, modify and share Dev Playground for any noncommercial purpose, including personal study, teaching and research. Commercial use isn't allowed. This makes it source-available, not open source in the OSI sense.

The bundled JavaScript libraries keep their own licenses, listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
