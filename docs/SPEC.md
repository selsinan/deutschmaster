# Product Specification (`docs/SPEC.md`)

## 1. Product Overview

- **Product Name:** **MitKarte** · *Mit Karte, bitte!* (Xcode target/repo name: `DeutschMaster`).
- **Purpose:** Offline-first iPhone study application for German exam preparation and daily life communication across CEFR **A1–C2**, localized in **Turkish (`TR`)**, **English (`EN`)**, and **German (`DE`)**.
- **Non-Goals / Legal Disclaimers:**
  - Exercises are original, independent study materials—**not** official exam simulations, placement tests, or pass/fail predictors.
  - Automated scoring on user-imported PDF mock exams only scores multiple-choice items when the PDF SHA-256 matches supported *Übungstest 1* editions; writing and speaking use manual rubric entry or non-official practice feedback.
  - No paid subscriptions, ads, or external paid LLM APIs are active in `v0.2.0`.

## 2. User Roles & Account Modes

| Role / Mode | Capabilities & Data Scope |
| :--- | :--- |
| **Guest (`owner = "guest"`)** | Full offline access to all tracks, cards, games, PDF word lists, mock exam reader, Whisper speech recognition, and Lumi on-device assistant. Progress stays on device (shared if two people use the same guest track on one phone). |
| **Authenticated User (`owner = UUID`)** | Email + password account with mandatory email confirmation (6–10 digit OTP code or `mitkarte://auth/callback` PKCE link). Gains per-account isolated progress, optional **Cloud Sync**, one-time **Guest Progress Import**, **Friendships**, **Card Sharing Inbox**, global logout, and self-service **Account Deletion**. |

- There are **no admin or moderator UI roles** inside the iOS client; database governance lives in Supabase RLS policies and `SECURITY DEFINER` RPCs.

## 3. Core Domain Concepts & Business Rules

### 3.1 Levels & Exam Tracks (`Track`)
- **CEFR Levels (`Level`):** `A1`, `A2`, `B1`, `B2`, `C1`, `C2`.
- **Exams per Level:**
  - `A1`: `telc Deutsch`, `Goethe`, `ÖSD` (+ `Start Deutsch · A1` form/request drill).
  - `A2`, `B1`: `telc Deutsch`, `Goethe`, `ÖSD`, `DTZ A2–B1`.
  - `B2`: `telc Deutsch`, `Deutsch-Test für den Beruf B2` (`DTB B2`), `telc Deutsch B2+ Beruf`, `Goethe`, `ÖSD`, `TestDaF`, `DSH`.
  - `C1`: `telc Deutsch`, `Goethe`, `ÖSD`, `TestDaF`, `DSH`.
  - `C2`: `Goethe`, `ÖSD`.
- **Track Isolation:** Progress (`ProgressBook`) is keyed by `"{owner}/{level}:{exam}"`. Switching tracks isolates personal cards, drafts, review schedules, and daily tasks. General B2 and vocational B2 (`DTB B2` / `B2+ Beruf`) maintain distinct curricula; **DTB B2** and **telc Deutsch B2+ Beruf** are distinct exams with different timings and question structures.

### 3.2 Vocabulary, Lookup & Spaced Repetition (FSRS-5)
- **Card Pool:** Built-in lexicon (97 core entries) + user's personal cards + imported publisher PDF word lists (10 official telc/VHS/Goethe DTZ PDFs parsed on-device; `DTZ` is mixed A2–B1 and excluded from automatic level pools until manually saved to a level).
- **Daily Five (`book.drop`):** Each local calendar day selects up to 5 non-archived (`!learned`) cards at or below the active track's level, prioritizing **unseen** cards first, then overdue (`due <= now`), then previously seen fresh cards, then future reviews.
- **4-Step Recall (`RecallSession`):**
  1. Preview card details & audio.
  2. Reflex check (article swipe/tap `der`/`das`/`die`, verb 3rd-person singular, or meaning). Missing a `-ung` noun's `die` article automatically schedules grammar rule `A1_UNG`.
  3. Cloze gap in context sentence.
  4. Active German recall from translation, followed by 4-grade self-rating (`Unuttum` / `Zor` / `İyi` / `Kolay`).
- **FSRS-5 Scheduling (`Review.swift`):** Uses default FSRS-5 19-weight vector targeting 90% retention without random fuzz. `again` reschedules +10 minutes (`600s`), keeps the card in `missed`, and re-queues it at the end of the session. Legacy 1-step games call `mark(correct:)` (first-time correct schedules +1 day).
- **Normalization & Spelling Safety (`CardLookup`, `Lexicon`):** Inflected forms (`ging` → `gehen`, `Mitarbeitern` → `der Mitarbeiter`) normalize automatically. Fuzzy typo suggestions (`Tish` → `der Tisch`) and wrong articles (`das Tisch`) **never** auto-save without explicit user confirmation.
- **Notebook OCR (`NotebookScanner`):** Scans a single page via `VNDocumentCameraViewController` or `PhotosPicker`. Rejects the image immediately if `VNDetectFaceRectanglesRequest` or `VNDetectHumanRectanglesRequest` finds any face/person. Requires per-word spelling confirmation (`ScanReview`) before saving; raw photos are never persisted.

### 3.3 Daily Course & Four Exam Skills (`Lesen`, `Hören`, `Schreiben`, `Sprechen`)
- **Offline Calendar Unlock (`DailyCourse`):** Day 0 unlocks 15 starter items per section (17–18 in Writing). Each subsequent local day since `libraryStart` unlocks +1 new exercise offline. Users can archive items via `Öğrendim` (`masteredExercises`) and restore them anytime.
- **Daily Goal (`book.tasks`):** 5-part daily progress bar (`daily` cards + `Lesen`, `Hören`, `Schreiben`, `Sprechen`).
- **Hören (`ListeningStudio`, `DialoguePlayer`):** 70 base dialogues + daily unlocks + short clips. Two modes:
  - *Study mode:* Unlimited replays, line-by-line transcript playback, tap-to-add word cards.
  - *Exam pace (`Sınav temposu`):* Hides transcript until grading and enforces official replay limits (2 listens for A1/A2/B1; 1 listen for B2/DTZ/C1/C2). Stopping mid-playback does not consume a listen.
- **Schreiben (`WritingStudio`, `WritingCheck`):** Minimum word count (A1: 5, A2: 8, B1: 12, B2: 18, C1/C2: 25), lexical diversity check, and German function-word signal check gate completion. Optional on-device `LumiAssistant` practice rubric (0–5 across 4 criteria, capped at 3,600 chars).
- **Sprechen (`SpeakingStudio`, `SpeakingRecorder`, `SpeakingCoach`):**
  - 3-turn structure: opening prompt (with target duration, e.g., 90s telc B2 / 120s DTB B2; 6-minute hard cap) + 2 dynamic follow-up questions from Lumi.
  - Recognition priority: (1) On-device **Whisper Base** (`ggml-base.bin`, 142 MiB, SHA-1 verified), (2) On-device `SFSpeechRecognizer` (`de-DE`), (3) Manual audio review/typing, or explicit **single-clip consent** to use Apple server speech recognition.
  - Temporary `.caf` recording is deleted immediately upon submission, cancellation, view disappear, or app backgrounding. Transcripts are not persisted to cloud history.

### 3.4 Grammar X-Ray (`Röntgen`), Games, Missions & News
- **Röntgen (`GrammarHome`):** Level-filtered grammar explanations and diagnostic cards. Mistakes enter `book.rules` (`RuleReview`) and resurface on the Dashboard at **1, 3, 7, and 14-day** intervals with rotated sentence variants. Exportable/mergeable as JSON (`ReviewBackup`).
- **Games & Missions:** Article game, verb conjugation (verbs-only pool), prepositions (10 topics × 12 sentences), writing redemittel (3 topics × 12 sentences), 58+ illustrated idioms/synonyms, and 12 everyday missions + `Gemeinsam etwas planen`.
- **Nachrichten (`News`, `NewsFeed`, `NewsReader`):** Fetches up to 6 Google News RSS headlines (last 24h, Germany or 16 Bundesländer) with XXE/DOCTYPE blocking, ephemeral cookie-less `URLSession`, and `WKWebsiteDataStore.nonPersistent()` in-app reader.

### 3.5 Mock Exams (`ExamShelf`, `TimedMock`, `ShortMock`)
- **8-Minute Short Mock:** Built-in B2 mini-mocks (`telc Deutsch`, `DTB B2`, `B2+ Beruf`) using iOS TTS.
- **User-Imported Booklets:** Users import their own licensed PDF + up to 12 MP3s (not bundled in the repo or app).
  - Exact SHA-256 match against supported *Übungstest 1* PDFs (`telc Deutsch B2`, `DTB B2`, `telc Deutsch B2+ Beruf`) unlocks timed sections, phone-width text reflow (`ExamReading`), wall-clock MP3 resume, answer sheet, and objective scoring (`DTBReview` calculates the 240-point estimate once manual writing/speaking rubric points are entered).
  - Any other PDF opens in free-practice `PaperReader` mode with timer, audio controls, and synced notes.

### 3.6 Cloud Sync & Social Sharing Rules
- **Opt-In 3-Way Sync (`ProgressSync.swift`):** Per-device, per-account toggle. Compares `local` and `remote` against `SyncLedger.base` (with writer receipts for idempotent retries) and optimistic concurrency (`expected` revision UUID in `save_progress`). Overlapping edits to the same key raise `SyncIssue.conflict` so the user chooses `Bu cihaz` or `Bulut`. Encoded payload limit: **4 MiB**. Paused while `readingExam == true`.
- **Social (`friends`, `inbox`):** Nicknames match `^[a-z0-9_]{3,24}$`. Sharing a card requires an `accepted = true` friendship in either direction. Accepting a shared card copies it into the active local personal deck and deletes the `inbox` row.
