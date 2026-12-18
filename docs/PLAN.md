# Roadmap & Prioritized Backlog (`docs/PLAN.md`)

Keep this backlog ordered by impact. When completing an item, move or update its status in [`docs/STATUS.md`](STATUS.md).

---

- [x] Add built-in timed mini tests across levels, retire booklet imports, add daily speaking and route the daily checklist to the next exercise.
- [ ] Verify on device with installed and missing language packs, silent mode, RSS without Apple Intelligence and a second test account after applying `Backend/friends.sql`.

- [x] Add per-track exam countdown, reversible card swipes, a focused repeat deck and same-level grammar cards.
- [ ] Device checks for swipe actions near the back gesture, date picker, countdown visibility and VoiceOver card menus.

## P0 — Working Tree Cleanup & Fast Bug Fixes (Completed)

- [x] **Lumi Academy through B2**
  - Includes a mixed daily session and limited rule detection on submitted speech, writing and check-ins. Check drag and drop, device dictation, voice playback and Dynamic Type on iPhone. The existing advanced rule cards remain available.
- [x] **Review spelling before saving personal cards**
  - Typed and selected words follow the same confirmation flow as scans. Changing the word clears the review and prior fields. Verify Vision, German keyboard suggestions and on-device generation on iPhone.
- [x] **Clean & Normalize `.xcstrings` and Project Diffs**
  - *Files:* `App/InfoPlist.xcstrings`, `App/Localizable.xcstrings`, `DeutschMaster.xcodeproj/project.pbxproj`, `.gitignore`.
  - *Done:* Added explicit `tr`/`en`/`de` translations for bundle names and 22 Xcode-extracted format/brand keys (satisfying `UpdateTests.testLanguageCatalog`), moved local `DEVELOPMENT_TEAM` to gitignored `Local.xcconfig`, and ignored Xcode workspace/scheme noise.
- [x] **Fix `LumiAssistant.parseCard` for Capitalized Idioms**
  - *Files:* `App/Services/LumiAssistant.swift`, `Tests/MitKarteTests.swift`.
  - *Done:* Noun-initial multi-word idioms (e.g., `"Bescheid sagen"`) now pass validation while bare single nouns without `der`/`die`/`das` remain rejected.
- [x] **Localize `SpeakingCoach.localReport` Focus Label**
  - *Files:* `App/Services/SpeakingCoach.swift`, `Tests/SpeakingTests.swift`.
  - *Done:* `localReport` now resolves `topicTitle(round.topic.move.focus)`.
- [x] **Play Audio Reliably When iPhone Hardware Silent Switch Is On**
  - *Files:* `App/ViewModels/StudyStore.swift`, `App/ViewModels/DialoguePlayer.swift`, `App/Views/TimedMock.swift`, `App/Views/ExamShelf.swift`, `App/ViewModels/SpeakingRecorder.swift`.
  - *Done:* Active audio playback configures `AVAudioSession` `.playback` (when not recording and `!isSilent`), and `SpeakingRecorder` restores `.playback` after releasing the microphone.

---

## P1 — `Nachrichten` Redesign, Performance & Storage Architecture

- [x] **Redesign `Nachrichten` as a Copyright-Safe, RSS-Only Single-Page Digest**
  - *Files:* `App/Services/NewsFeed.swift`, `App/Views/News.swift`, `App/Views/RegionalNews.swift`, `Tests/UpdateTests.swift` (removed `App/Views/NewsReader.swift`).
  - *Done:* `Nachrichten` now renders a single-page RSS-only digest with a 15-minute in-memory cache, `GermanFeed.region(for: WeatherPlace?)` auto-region defaulting across DE/EN/TR Bundesland names, zero raw snippets or persisted article text, local `Lexicon` headline keyword cards, `StudyText` + TTS, and direct Safari `Link` source attribution.
- [x] **Unified First-Launch Setup (Language → Level/Exam → Optional City)**
  - *Files:* `App/DeutschMaster.swift`, `App/Views/WeatherSettings.swift`, `App/Localizable.xcstrings`.
  - *Done:* Extracted reusable `CitySearchContent` and added an optional, skippable `03 / Şehir` step in `Selector` so language, level/exam, and city are configured up front for both `Lumi` weather outfits and `Nachrichten` region defaulting.
- [ ] **Debounce Draft Persistence & Move `StudyArchive` Off `UserDefaults`**
  - *Files:* `App/Views/Writing.swift`, `App/Views/TimedMock.swift`, `App/ViewModels/StudyStore.swift`, `App/Services/ProgressSync.swift`, `Tests/AccountSyncTests.swift`.
  - *Done when:* Typing in `Writing` / `TimedMock` uses local view state + debounced persistence instead of encoding `ProgressBook` on every keystroke, and per-owner `ProgressBook` / `MockAttempt` blobs migrate transparently from `UserDefaults` to atomic JSON files in `Application Support` (preserving backward-compatible one-time read fallback).
- [ ] **Session-Scoped Whisper Context Caching**
  - *Files:* `SpeechRuntime/Sources/SpeechRuntime/GermanDecoder.swift`, `App/Views/SpeakingStudio.swift`.
  - *Done when:* `GermanDecoder` reuses the loaded `whisper_context` across turns within `SpeakingStudio` (and `SpeechComparisonView`) and exposes an explicit `unload()` called before `FoundationModels` report generation, on view disappear, and on `UIApplication.didReceiveMemoryWarningNotification`.
- [ ] **Exclude Imported PDFs/MP3s & WordLists from iCloud Backup**
  - *Files:* `App/Views/ExamShelf.swift`, `App/Services/WordListFiles.swift`.
  - *Done when:* `Documents/PracticePapers` and `Application Support/WordLists` directories set `URLResourceValues.isExcludedFromBackup = true`.

---

## P2 — App Store Readiness & Supabase Hardening

- [ ] **Social Moderation: Block User & Report Card (Guideline 1.2)**
  - *Files:* `Backend/setup.sql` (plus new idempotent `Backend/moderation.sql` & `Backend/policies.test.sql`), `App/Services/Cloud.swift`, `App/Views/Accounts.swift`.
  - *Done when:* Users can block abusive senders (`blocked_users` table enforced in `friends` & `inbox` RLS), and report inappropriate shared cards.
- [ ] **Harden `register_nick()`, Restrict Profile Enumeration & Add Indexes**
  - *Files:* `Backend/setup.sql`, new idempotent migration in `Backend/`, `App/Services/Cloud.swift`, `App/Views/Accounts.swift`.
  - *Done when:* Pre-signup nickname collision check exists, `register_nick()` handles race collisions without breaking email confirmation, `profiles` lookup goes through an exact-match RPC rather than open `USING (true)` table scan, and `friends(recipient)` + `inbox(recipient, sent desc)` are indexed.
- [ ] **Complete `PrivacyInfo.xcprivacy` for App Store Submission**
  - *Files:* `App/PrivacyInfo.xcprivacy`.
  - *Done when:* Optional Supabase collected data types (`email`, `user ID`, `user content`) and any required-reason APIs used by `whisper.xcframework` / app code are declared and pass Xcode Organizer `Validate App`.
- [ ] **Share Language & Daily Card with `DailyWidget` via App Group**
  - *Files:* `DailyWidget/TagesKarte.swift`, `App/DeutschMaster.swift`, `App/ViewModels/StudyStore.swift`, entitlements.
  - *Done when:* Widget respects in-app `translation` language and optionally surfaces cards from the active track.

---

## P3 — Testing, CI/CD & Product Expansion

- [ ] **Add GitHub Actions CI & iOS Simulator XCTest Target**
  - *Files:* `.github/workflows/ci.yml`, `DeutschMaster.xcodeproj`, `Tests/`.
  - *Done when:* Every push/PR runs `Scripts/check_ios.sh` + local PostgreSQL SQL policy/progress tests, and an Xcode unit test target covers `@MainActor` `ViewModels` (`StudyStore`, `SpeakingRecorder`, `DialoguePlayer`).
- [ ] **Expand Built-In Core Lexicon & Content QA**
  - *Files:* `App/Models/Content.swift`, `App/Models/LessonLibrary.swift`, `Tests/LearningLibraryTests.swift`.
  - *Done when:* Built-in offline starter lexicon grows beyond 97 entries across A1–C2 so users have deeper out-of-the-box pools before downloading external PDFs, with editorial review of exam formats.
- [ ] **Sign in with Apple & Universal iPad Layout**
  - *Files:* `App/Views/Accounts.swift`, `App/Services/Cloud.swift`, `DeutschMaster.xcodeproj` (`TARGETED_DEVICE_FAMILY = "1,2"`).
  - *Done when:* Users can authenticate via Sign in with Apple against Supabase, and iPad split/sheet layouts are verified for built-in mock exams.

## Device checks for the card and vocabulary changes

- [x] Add Back and progress to the introduction, collapse the initial Lumi composer, prioritize the next task and make card rows expandable.
- [x] Adapt the daily checklist, synonym modes and grammar answer buttons for larger text. Verify the language selector launches in the iPhone 17e simulator.
- [ ] Check the six-step tour, VoiceOver selections and large text on a small screen. Confirm that scrolling past a card leaves its opening count unchanged and expanding it counts once per day.
- [x] Run Swift and Python tests for `f9f4e7b` and check the 20-text, 80-question grammar inventory.
- [x] Build the simulator app and widget, verify the signed device build and launch on iPhone 13 mini.
- [ ] Run `testPublisherFiles` with `MITKARTE_PDFS` pointing to the ten original PDFs.

- Check switching between all three practice modes on a small iPhone, including B2.
- Verify the original A1 and B1 PDFs against the rebuilt lists and check that lesson labels and clipped fragments are absent.
- Test opening, answering, completing and restoring cards across calendar boundaries and syncing two devices. Check offline lookup of “Wegen” and all 20 grammar texts.
