# Project Status & Known Gaps (`docs/STATUS.md`)

*Last updated: 2026-12-18 · Version: `0.2.0` (Build `2`) · Active branch: `codex/ios-test`*

## 1. What Exists Now

- The six-step introduction shows progress and supports Back. Today starts with a collapsed Lumi composer. Expanding or closing it leaves the stored energy choice unchanged. The next exercise appears above a checklist that reflows with screen width and text size.
- The card library shows compact word and meaning rows. Expanding a row reveals pronunciation, examples and actions. Only expanding a row counts as opening a card in this list. Swiping remains available on collapsed rows.
- Synonym practice stacks its mode buttons at larger text sizes. Sprachbausteine options have a 44-point minimum height and expose the selection to VoiceOver.

- Optional exam dates belong to the current track. Profile edits, hides or removes the date. Today uses calendar days and hides past dates. Cloud sync includes the date and visibility.
- Card list swipes and the card menu move words to Completed or Review. Restoring a completed word prioritizes it without resetting its review history. A successful review clears the manual queue entry. The grammar shortcut opens current-level rules with worked examples and a practice question.

- Language is selected once and editable in Profile. The daily checklist opens each skill, suggests the next incomplete step and counts submitted practice independently of scores. A daily speaking prompt accompanies reading, listening and writing. Cards use local examples and installed German translation packs on iOS 18+ when available.
- **Onboarding & Trilingual UI:** First-launch language selector (`TR`, `EN`, `DE`), 6-step interactive card/grammar/speaking intro, guest mode, and CEFR `A1–C2` exam track selector (`~18.6k` lines of Swift across `App/`, `SpeechRuntime/`, `DailyWidget/`, and `Tests/`).
- **Vocabulary & Spaced Repetition:**
  - 97 built-in lexicon entries + FSRS-5 4-step `RecallSession` + `Commute` hands-free audio drill.
  - On-device PDF downloader & coordinate-aware parser for 10 official telc / VHS / Goethe DTZ word lists (`WordListFiles`).
  - Typed, selected and scanned words require final spelling confirmation. Local lookups include expressions, imported glosses and matching offline example sentences. On supported devices Lumi fills missing data and estimates the word level. Unknown words can still be entered manually.
  - Camera / photo `NotebookScanner` with Vision face/human rejection and mandatory spelling confirmation.
  - Searchable Phrasebook (`Kalıp cümleler`) and 58+ illustrated `Lumi` idioms & synonyms.
- **Four Exam Skills & Daily Unlocks:**
  - Offline daily course generator (`DailyCourse`), `Lesen` evidence drills, `Hören` (70 base dialogues + exam-pace listen limits + 2-voice TTS `DialoguePlayer`), `Schreiben` (`WritingCheck` + optional `LumiAssistant` rubric), and `Sprechen` (142 MiB offline Whisper Base via `whisper.cpp` v1.8.7 + `SFSpeechRecognizer` fallback + `DEBUG` WER comparison tool).
- **Grammar, News, Weather & System Integrations:**
  - Lumi Academy in the grammar tab offers 15 topics per level from A1 through B2. Each has five German sentences practiced through choice, word ordering, gap entry and dictation, plus a transfer prompt. Topic progress and FSRS dates sync with the current study book. Free answers use limited pattern checks or optional on-device feedback. No free text or audio is stored by Academy.
  - `Röntgen` grammar cards with 1/3/7/14-day error queue and JSON backup/merge (`ReviewBackup`).
  - RSS news opens on a compact list of up to six linked headlines. Compatible devices can rephrase each item locally. Only feed metadata is fetched.
  - Open-Meteo city weather (configurable during first-launch setup or in `Profil`) driving both `Lumi` outfits (`sweater`, `shirt`, `umbrella`, `scarf`) and `Nachrichten`'s default region.
  - `Tages-Karte` Home/Lock Screen widget, `Almanca artikel bul` AppIntent/Shortcut, and CoreSpotlight noun indexing.
- **Mock exams** use five 8-minute original sets per track, plus the existing B2 telc and professional drills. Reading and listening use answer keys and evidence. Writing is self-assessed. File import and browsing are disabled, preserving existing local files.
- **Supabase Auth, Sync & Social:** Email/password + OTP/PKCE verification, Keychain `SessionLease` rotation, opt-in 3-way `ProgressSync` (4 MiB limit), guest-to-account import, friend requests, card inbox sharing, and account deletion.

## 2. How to Run & Verify

### Run in Xcode (Simulator or Device)
1. Open `DeutschMaster.xcodeproj` in Xcode 16+ (Xcode 26+ SDK required to compile `FoundationModels` paths).
2. Select scheme **`DeutschMaster`** and an iOS 17+ iPhone simulator → press `⌘R` (Guest mode works with zero config).
3. For real iPhone signing & Supabase cloud features, create gitignored `Local.xcconfig` in the repo root (see [`docs/TECH_STACK.md`](TECH_STACK.md#5-build-configuration--environment-variables)).

### Non-Destructive CLI Check
```bash
bash Scripts/check_ios.sh
```
Runs `swift test`, `python3 -m unittest discover -s Scripts -q`, and unsigned simulator `xcodebuild`.

### Import Mock Exam Booklets into Simulator
```bash
python3 Scripts/import_telc.py ~/Downloads/telc_deutsch_b2.zip
python3 Scripts/import_telc.py ~/Downloads/b2-modelltest-bsk.pdf --audio-from ~/Downloads/DTB_B2.zip
```

## 3. Known Gaps, Bugs & Technical Debt

### App Store & Platform Compliance Gaps
- **Social moderation** requires the idempotent `Backend/friends.sql` rollout on existing installations for decline and unfriend actions. Local aliases, editing a received copy and discarding mail are available. Blocking and reporting remain open.
- **Privacy Manifest (`App/PrivacyInfo.xcprivacy`):** Missing `NSPrivacyCollectedDataTypes` declarations for optional Supabase account/sync data and needs verification for `whisper.xcframework` C/C++ Required Reason APIs (e.g., `SystemBootTime`).
- **iCloud Backup Exclusion (Guideline 2.23):** `Documents/PracticePapers` (up to 180 MB PDFs/MP3s in `ExamShelf.swift`) and `Application Support/WordLists` (`WordListFiles.swift`) do not set `isExcludedFromBackup = true`.
- **Widget Sandbox Isolation:** `DailyWidget` uses `UserDefaults.standard` without an `App Group`, so in-app language changes and personal/daily cards are not shared with the widget.

### Runtime Bugs & Performance Bottlenecks
- **Keystroke-Level `UserDefaults` Serialization:** `Writing.swift` binds `TextField` directly to `store.book.drafts[...]`, triggering `StudyStore.book.didSet` → full `ProgressBook` JSON encoding + `UserDefaults` write + sync task rescheduling on **every keystroke**.
- **Whisper Model Reload Churn:** `SpeechRuntime/.../GermanDecoder.swift` initializes and frees the 142 MiB Whisper context from disk on every single `transcribe()` call rather than caching across a 3-turn `Sprechen` session.

### Backend & Testing Gaps
- **`register_nick()` Confirmation Failure Risk:** In `Backend/setup.sql`, if two unconfirmed signups pick the same `nick`, the second user's email confirmation `UPDATE` on `auth.users` throws a `UNIQUE` violation in the trigger and blocks confirmation.
- **Profile Enumeration & Missing Indexes:** `public.profiles` allows `SELECT ... USING (true)` for any authenticated user (enabling bulk scraping instead of exact-match lookup), and `friends(recipient)` / `inbox(recipient, sent desc)` lack secondary indexes.
- **No ViewModel Unit Tests or Automated CI:** `Package.swift` excludes `App/ViewModels/`, `DeutschMaster.xcodeproj` has no `XCTest` target, and there is no `.github/workflows` CI pipeline yet.

## Card and vocabulary changes at `f9f4e7b`

On 2026-12-18, `bash Scripts/check_ios.sh` passed with Xcode 27.3. The run included 127 passing Swift tests, all 6 Python tests and the unsigned simulator build of the app and widget. The optional `testPublisherFiles` integration test was skipped because `MITKARTE_PDFS` was unset.

The signed Debug build passed signature verification and launched on an iPhone 13 mini running iOS 26.6.1. Both the app and widget processes were running after launch. An iPhone 17e simulator running iOS 27.3 reached the three-language selection screen. The interactive checks in PLAN.md remain open.

The dashboard counts distinct cards opened, answered and completed in the current calendar day, week or month. The latest timestamp per action and card is retained. Restoring a completed card does not erase the action. Older saves have no activity timestamps. The deck links directly to completed cards. Practice uses separate buttons for synonyms, expressions and the personal deck. Sprachbausteine contains 20 texts with 80 questions. Reading lookup includes offline glosses for common connectors and shift vocabulary. Alphabetic A1 and B1 caches rebuild from local PDFs.
