# AGENTS.md — MitKarte (`DeutschMaster`) Context Router

Keep context lean. Do **not** read every file in `docs/` up front—load only the document(s) matching your current task.

## Parallel sessions

- Use `codex/ios-app` for app engineering and `codex/learning-content` for learning materials. Verify your assigned branch before editing. Both open PRs against `codex/ios-test`.
- Resume from the latest branch commit and open PR summary. Check overlapping files before editing. Leave a short handoff with tests and next step in the PR. See [parallel development](docs/PROCESS.md#parallel-development-for-mitkarte) for coordination.

## Context Routing Table

| If the task is about… | Read |
| :--- | :--- |
| What the product does, roles, business rules | [`docs/SPEC.md`](docs/SPEC.md) |
| Stack, infrastructure, env vars | [`docs/TECH_STACK.md`](docs/TECH_STACK.md) |
| Branching, CI/CD, deploy, rollback, migrations, prod access | [`docs/PROCESS.md`](docs/PROCESS.md) |
| UI, colors, fonts, components, UX audit | [`docs/BRAND.md`](docs/BRAND.md) (+ [`docs/uiux.md`](docs/uiux.md), [`docs/UX_DESIGN.md`](docs/UX_DESIGN.md)) |
| What exists now, how to run it, known gaps | [`docs/STATUS.md`](docs/STATUS.md) |
| What to do next, backlog | [`docs/PLAN.md`](docs/PLAN.md) |

## Repository Map

- `App/` — iOS SwiftUI app target (`DeutschMaster`, display name **MitKarte**):
  - `Models/` — Pure `Foundation` domain logic (`Study.swift`, `Review.swift` FSRS-5, exams, lessons, listening, grammar, word lists). Shared with `StudyCore` SwiftPM target.
  - `Services/` — Networking, 3-way sync, Keychain lease, localization, RSS, weather, PDF table ingestion, Foundation Models (`LumiAssistant`), coaching. Shared with `StudyCore`.
  - `ViewModels/` — `@MainActor` stateful coordinators (`StudyStore`, `StudyAccount`, `SpeakingRecorder`, `OfflineGermanSpeech`, `DialoguePlayer`).
  - `Views/` & `Mascot/` — SwiftUI screens, UIKit bridges (`Passage`, `PaperPage`, `ArticleBrowser`, `DocumentCamera`), and `Lumi` sprite-sheet mascot.
- `SpeechRuntime/` — Local Swift package wrapping `whisper.cpp` (`v1.8.7` XCFramework) via `GermanDecoder` actor.
- `DailyWidget/` — WidgetKit extension (`TagesKarte`) + interactive `FlipArticle` `AppIntent`.
- `Backend/` — Supabase PostgreSQL schema, RLS policies, auth email template, and local SQL policy/sync test suites.
- `Tests/` — SwiftPM unit tests (`StudyTests` against `StudyCore`).
- `Scripts/` — Non-destructive build/test runner (`check_ios.sh`) and simulator exam booklet importer (`import_telc.py` + `test_import_telc.py`).

## Golden Rules for Agents

1. **Source Language & Localization:** Turkish (`tr`) is the Xcode `developmentRegion` and source language for `Localizable.xcstrings` and `InfoPlist.xcstrings`. Every user-facing string must use SwiftUI literal keys or `L("...")` (`App/Services/Localization.swift`) and stay translated across `tr`, `en`, and `de`—while German learning examples and exam prompts remain in German.
2. **Offline-First & Privacy by Default:** Guest mode must work 100% offline without Supabase configured. Never send audio, photos, or personal notes to third-party servers without explicit per-action user consent (e.g., per-clip Apple Speech approval; notebook photos stay in-memory and reject faces/people via Vision).
3. **Keep `StudyCore` Platform-Clean:** Files in `App/Models/` and `App/Services/` compile under `swift test` on macOS via `Package.swift`. Guard iOS-only frameworks (`UIKit`, `AppIntents`, `CoreSpotlight`, `PDFKit`, `FoundationModels`) with `#if os(iOS)` or `#if canImport(...)`.
4. **Never Commit Secrets:** `Local.xcconfig` is gitignored and holds local signing IDs and the Supabase **publishable** key. Never place service-role keys, database passwords, or SMTP credentials anywhere in the repo or client bundle.
5. **Verify Before Finishing:** Run `bash Scripts/check_ios.sh` (or the individual `swift test`, `python3 -m unittest`, and unsigned `xcodebuild` commands) and update `docs/STATUS.md` / `docs/PLAN.md` when behavior or backlog state changes.
