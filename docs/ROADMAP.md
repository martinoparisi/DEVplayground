# Roadmap and TODO

Status as of 2026-11-22. ✅ done and tested · 🟡 partial · ⬜ not started.

## Phase 1 — Foundation
- ✅ Xcode project (XcodeGen), Swift 6, macOS 14+, universal Release build, DMG script (`Tools/make-dmg.sh`)
- ✅ Architecture: Core (tested without UI) + App; design system; app icon and branding
- ✅ Navigation: sidebar, stacks, inspector, menus and shortcuts, ⌘K search
- ✅ SQLite persistence with migrations, backup/restore, JSON export/import
- ✅ Settings and onboarding

## Phase 2 — Learning engine
- ✅ Data-driven catalog (42 technologies), courses/modules/lessons, content loader and validator, content packs
- ✅ Progress, mastery per skill, streaks, study time, recommendations
- ✅ Exercise grading: processes, SQL (SQLite, PostgreSQL, MySQL), web (WebKit), configuration files (YAML/Dockerfile)

## Phase 3 — Editor
- ✅ CodeMirror 6 with 20+ languages, autocomplete, folding, search/replace, lint markers, per-document undo, themes
- ✅ Formatting: Prettier (JS/TS/JSX/CSS/HTML/JSON/Markdown/YAML/GraphQL) and sql-formatter in the editor; clang-format and swift-format from Xcode; gofmt, rustfmt, ruff/black, shfmt when installed

## Phase 4 — Runtimes
- ✅ Python, Node, TypeScript, C, C++, Swift, Java, Kotlin, Go, Rust, PHP, Bash, Assembly (arm64), SQLite, WebKit
- ✅ Optional Docker backend: Go, Rust and PHP images; PostgreSQL 16 and MySQL 8.4 servers — downloads only on request
- ✅ Optional Python package environment (NumPy, pandas, Matplotlib, scikit-learn; PyTorch) and Kotlin compiler download (SHA-256 verified)
- ✅ Detection, versions, install guidance, test button, availability states with explanations

## Phase 5 — Playground
- ✅ Code workspaces with tabs, file operations, interactive stdin, problems panel, **PTY terminal in the sandbox**
- ✅ Web playground with offline React, React Native for Web, Tailwind and GraphQL libraries
- ✅ SQL playground on SQLite, PostgreSQL or MySQL
- ✅ API playground: HTTP client and WebSocket tester against the local practice server or any URL
- ✅ Git Lab simulator

## Phase 6 — Interactive education
- ✅ Knowledge checks (5 types), exercises, progressive hints, gated solutions, error explanations, spaced repetition
- ✅ Guided projects: Python calculator, responsive portfolio, C word index, SQL sales report, Java task CLI, React expense tracker, Go URL shortener (net/http + httptest), ML house prices (pandas + scikit-learn)

## Content
- ✅ 45 courses (one per technology plus Python, JavaScript and SQL Intermediate) — 221 lessons, 243 exercises, every solution/starter/example/predict answer verified by the test suite

## Phase 8–9 — Polish and release
- ✅ Light/dark/system appearance, reduced motion, accessible labels, empty states
- 🟡 XCUITest smoke tests (onboarding, exercise grading, playground run) in the `DevPlaygroundUITests` scheme — they build; running them needs macOS UI-automation permission granted once (run from Xcode, or `automationmodetool enable-automationmode-without-authentication`)
- 🟡 Distribution: ad-hoc signed DMG; Developer ID signing + notarization supported by the script but need an Apple Developer account
- ✅ Localisation: interface and all content (45 courses, 221 lessons, 243 exercises, 8 projects, 42 technologies) in English and Italian, following the macOS language; content overlays are checked by `translationsMatchTheOriginals`

## Known limits
- Framework toolchains that need npm/Maven/Xcode projects (Next.js, Angular, Astro, Spring Boot, SwiftUI, Electron, Expo) are taught with their real building blocks; creating full projects happens in your own terminal (each course's last lesson shows how).
- Swift macros can't run inside the sandbox; Kotlin has no official Docker image (local or downloaded compiler instead).
- Docker containers can't reach the practice server (they have no network at all).

## Next ideas
1. Spaced repetition for code snippets in the Code Library.
