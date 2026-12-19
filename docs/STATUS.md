# Project Status & Known Gaps (`docs/STATUS.md`)

*Last updated: 2026-12-19 · Version: `1.0` (Build `4`) · Active branch: `codex/ios-test`*

## 1. What Exists Now

### Sign-in and interactions · 1.0 (4)

Apple sign-in uses the system sheet, a per-request nonce and the existing Supabase session and Keychain flow. Apple is enabled in the live project and the signed app profile. Google uses a system web authentication session with PKCE. The live settings advertise Apple, Google and email sign-in. Each social button appears only when the corresponding provider is enabled. First and repeat sign-in still need a user check on hardware. Email sign-in, recovery and local guest study remain available. No provider secret is bundled.

The live `20261219042329 mitkarte_social_signin` migration creates a profile for an account already confirmed at insertion. The existing email update trigger stays in place. The post-deploy check found zero confirmed accounts missing a profile and no new advisor warnings. Isolated SQL tests covered nickname conflicts and repeat application.

Today uses native task zoom from iOS 18 and system prominent glass buttons from iOS 26. The introduction, sign-in form, daily counters and recall cards use short state changes. Reduce Motion suppresses custom movement and zoom. Earlier iOS versions retain system navigation and prominent buttons.

The iOS check ran 168 Swift tests with one optional publisher fixture skipped and zero failures, plus 15 passing Python tests and an unsigned simulator build. The signed Release app and widget passed local checks. Xcode archived version 1.0 (4) and exported a local Apple Distribution IPA. The release checker verified both packages, Apple sign-in entitlements and all three sets of debug symbols. The iPhone 13 mini reported 1.0 (4) after an in-place install. A follow-up launch check confirmed the app process was running. The iPhone 14 is included in the development profile but Xcode could not reach it over Wi-Fi. This build has not been uploaded to TestFlight. The three public privacy pages match the updated in-app account disclosure (support repository `8b8377f`).

### TestFlight preparation · 1.0 (3)

The previous TestFlight build uses version 1.0 (3) for the app and widget. The sign-in and Profile screens link to an offline privacy policy in Turkish, English and German. Profile no longer shows an unrelated subscription link or beta pricing copy. The policy includes the third-party speech notices. The privacy manifest now includes game data. The export declaration reflects the current use of Apple system cryptography.

The [support](https://selsinan.github.io/mitkarte-support/) and [privacy](https://selsinan.github.io/mitkarte-support/privacy.html) pages are live in a separate repository. HTTPS checks matched all six localized pages and their stylesheet. Localized store descriptions, TestFlight instructions and review notes are prepared separately from the source repository.

The release check passed 164 Swift and 15 Python tests, with the optional publisher-PDF fixture skipped. The unsigned simulator build, signed Release archive and Apple Distribution export succeeded. `Scripts/check_release.py` verified the app and widget profiles and matched the app, widget and Whisper dSYMs.

Three guest UI tests passed on a dedicated iPhone simulator in Turkish, English and German. The local release folder contains six 1320 × 2868 RGB screenshots per language. The privacy screen was checked separately in each language.

Xcode Organizer created the Turkish-primary MitKarte record in App Store Connect and uploaded 1.0 (3). TestFlight finished processing the build and showed `Ready to Submit`. The internal test group has automatic distribution disabled. The external group was created with a public link capped at 20 testers, verified at 0 of 20. The link stays out of Git.

App Store Connect saved the beta descriptions, feedback address, localized privacy links and build test instructions for Turkish, English and German. The review contact and notes were saved separately. A fresh check of the external group's Builds tab showed 1.0 (3) as `Waiting for Review`. The external build was submitted to TestFlight App Review. Apple approval is pending. Until approval, testers see `No Builds Available` and the public link cannot accept anyone. Keep the pending submission in place. After approval check whether automatic distribution started or the build needs Start Testing.

### Navigation and friend games

Today now shows Lumi, the optional countdown, daily tasks, relevant recommendations and progress. Practice owns the news and exam catalog. Games has a dedicated tab with eight offline activities and a separate online word duel. The same skill opens from the daily card, study menu, exam plan or end of a lesson. Localized labels keep the original saved task IDs.

Word duels use three rounds of ten letters drawn from 18 original racks. Each player builds a different German word per round from the supplied clues. A letter scores one point and a pass scores zero. Matched cards supply meanings and examples. The server validates turns and stores only accepted words or passes, the selected boards and match metadata. Each friendship retains one open match and the latest completed result. Blocking or removing a friend deletes their matches together.

Signed builds from `85275bf` updated the iPhone 13 mini and iPhone 14 in place. The testers confirmed a working duel on both phones. An aggregate server check confirmed an accepted match and two moves. Games badges count invitations and turns requiring a response. Returning to the foreground or opening Games refreshes the count for signed-in friends. Only the lobby and match screens poll while visible. There are no push notifications.

### Supabase rollout on 19 December 2026

The hosted project recorded `20261219025315 mitkarte_account_privacy`, `20261219025334 mitkarte_word_duels` and `20261219025906 mitkarte_social_hardening` in order. Profile, friendship and sync row counts were preserved. All seven public tables have RLS. Clients cannot call the confirmation trigger directly. Three new foreign key indexes and nine updated policies cleared the missing-index and per-row Auth checks. The local disposable PostgreSQL run applied these three migrations twice and tested sharing in both directions, privacy, sync, duel turns and concurrent submissions.

The health check was clear. Remaining warnings cover seven [authenticated functions](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable) used by the app or policies, and [leaked password protection](https://supabase.com/docs/guides/auth/password-security#password-strength-and-leaked-password-protection), which requires Pro. Reports and matches intentionally have no client table privileges or permissive policies. Retain the new indexes while traffic is low.

Email signup, confirmation and custom SMTP were enabled. The project limit was 30 emails per hour. The existing site URL `mitkarte://auth/callback` is now explicitly allowed as a redirect. Two earlier recovery requests returned HTTP 500, followed by HTTP 200. Verification of delivery and password reset with a disposable mailbox is still pending. The database measured about 12 MB on Free. For pilot sizing see [the operating notes](PROCESS.md#free-plan-monitoring).

Verification on 19 December 2026 passed 164 Swift tests and 15 Python tests. The external publisher-PDF fixture was skipped. The unsigned Debug build launched on the iPhone 17e simulator. A separate simulator copy with synthetic data displayed the Turkish study menu and duel, the German dashboard and the English games list. Local PostgreSQL checks covered two competing submissions of the same turn. Exactly one succeeded.

The welcome banner capitalizes the first character of the nickname using the app language. Stored account names and guest greetings remain unchanged.

### Dashboard shortcuts, vocabulary and accounts

The earlier device check covered 156 Swift and 15 Python tests, with one optional local PDF test skipped. Both simulator and signed Debug device builds succeeded. The in-place iPhone 14 update reached the active dashboard with a matching launch PID. No account data was used for password tests.

The leading speaker shortcut opens the same voice settings as Profile. An enabled upcoming exam banner sits just below Lumi. A separate simulator guest with a 1 April 2027 exam displayed the banner above the daily scenario.

Strich, Sturm, Nagel and Kopf now have local forms, three meanings and two example sentences each. When a selection comes from an exact known idiom example, the preview and saved card show the idiom separately from the selected word.

Signed-in users can change their password above Sign Out. The form validates the new password twice, checks the current password through a fresh sign-in for the same account and returns to login after a successful update. Guest mode and email recovery remain separate. Only local validation and guest rejection were tested. No live password was changed.

### Practice, audio and daily reviews

Decorative sprite sheets no longer receive touches outside their tiles. Synonym practice restarts on a committed mode change. The nine A1 tiles and four shared scenes have new square artwork, and library titles wrap. Without Apple Intelligence, Lumi offers local lookup of words and grammar topics with examples, audio and level-aware ranking. It does not answer arbitrary questions offline.

The timed train mute control and its playback gates were removed. German synthesis reads common abbreviations and times aloud. Dialogues pause longer after questions and avoid synthetic pitch shifts. If only one high-quality voice is available both roles can share it. The selected voice is shown in Profile. Imported recordings are unchanged.

Daily review charts reserve one fixed slot per day across 7 or 30 days. Dates before tracking started have no count. The chart counts distinct reviewed cards, independently of opened cards.

The simulator build and 15 Python tests passed. 154 Swift tests passed and the optional publisher fixture test was skipped. The simulator reached the active language screen. Physical taps, chart rendering and voice quality still need interactive verification.

### Launch and first use

The iOS launch screen uses the existing LumiMark asset and an adaptive background. A new installation presents language selection before starting account restoration. Once the language is selected, a stable root hosts the loading task and Lumi progress. Speech synthesis initializes on first speech. In a Debug build, launching with `-MitKarteLaunchCheck` writes only the PID and visible screen category to `Library/Caches/MitKarteLaunchCheck.txt` after the screen is active. Compare the PID to the current launch to avoid treating stale files as success. The simulator reached both language selection and introduction. A signed Debug build reached the active dashboard on iPhone 14 with a matching PID. The earlier prolonged stall was not isolated to a single cause.

Today now uses a LazyVStack to defer offscreen sections. On the iPhone 17e simulator (Debug, B2 Beruf guest), median time from App.init to the first main queue callback after dashboard appearance fell from 847 to 624 ms. The portion after onAppear fell from 505 to 291 ms. Each build had one warm-up and three process relaunches in an isolated test app. This excludes OS startup and does not measure first pixels or establish the cause of the iPhone stall.

On the final Debug build, three simulator launches reached the language screen with matching process IDs. From the return of simctl launch to the active-window marker, the first run after installation took 7.67 s and subsequent runs took 1.43 and 1.37 s. The debug probe now retries while the window activates. The slower first run remains open. No PDFs were found in the app bundle or simulator word-list cache.

The final check passed 151 Swift tests, 15 Python tests and the unsigned simulator build. The optional macOS publisher fixture test passed before the temporary PDFs were removed and was skipped on the final run.

### Daily pace

Profile lets each owner choose 5 (default), 10 or 15 cards on this device. The setting applies across tracks when refreshed. Same-day changes preserve the existing prefix, tasks and lesson. Resume checkpoints include the original deck so additional cards can join an unfinished session. Completed tasks stay earned. The dashboard task counter still measures five skills. A limited pool can yield fewer cards.

### Content quality and publisher cache retirement

The app no longer downloads, imports or indexes publisher vocabulary tables. A background task removes only the ten known cache filenames and their JSON and version markers from Application Support/WordLists. Personal cards, review records, external files and PracticePapers remain in place. Old page labels are hidden from sentence previews. Fewer words are available for automatic lookup. Unknown words can still be added manually. The local macOS parser is retained for optional fixture tests.

The 105 core cards each have two examples. New B1 entries for der Unfall and abnehmen include translations and inflections. The 115 level rules have 42 localized headings. Academy groups its 80 lessons by topic and keeps their original review IDs. ContentContractTests checks raw rows, localized chapter coverage, example lookup, cache cleanup and same-day card replacement. These checks do not certify every translation or license.

### Workplace German · A1–B2

Grammar → German at work opens four original messages at each of A1, A2, B1 and B2. The 64 gaps use existing rule IDs and the same answer review and error notebook as the original 20 general texts. Topic labels are localized in Turkish, English and German. All exercises are bundled and work independently of editorial source files.

### Full original DTB B2 Beruf exams

Select B2 and DTB B2 Beruf in the exam shelf. Textilservice Nord and Stadtgarten Catering each contain 58 numbered tasks across five written sections (45 + 20 + 20 + 5 + 35 minutes), followed by three paired speaking activities (16 minutes). These are independent practice papers following the [telc format](https://www.telc.net/sprachpruefungen/deutsch/dtb-deutsch-test-fuer-den-beruf/deutsch-test-fuer-den-beruf-b2/) and [BAMF sample structure](https://www.bamf.de/SharedDocs/Anlagen/DE/Integration/Berufsbezsprachf-ESF-BAMF/BSK-Konzepte/b2-modelltest-bsk.pdf?__blob=publicationFile&v=10). They need no imported files. The compact sets and existing imported PDF scoring are preserved.

Each stage starts manually and uses an absolute deadline. Local progress, answers, drafts and completed listening clips are keyed by user and edition. Each of 14 German device-synthesized clips is started manually and allows one complete playback. Pacing differs from a continuous exam recording. Speaking uses partner prompts without recording. Answer keys score 52 objective items (126 points). Six written responses and the paired oral tasks require self-assessment before an estimated total out of 240 appears. The app supplies review notes, transcripts and limited writing checks. This is not a certified result.

### DTB B2 Beruf practice

The all-sections shelf includes two original compact sets on workplace bicycle servicing and museum audio guides. Each covers six modules with seven scored questions, three writing tasks and one speaking task. These are offline drills without official timing or scoring. The optional [Telegram topic counter](CONTENT_ENGINE.md) reads a single local JSON export. It has only been tested on synthetic messages.

### Local content engine

[Local instructions and design](CONTENT_ENGINE.md) cover PDFKit, Vision OCR, CSV and optional ZIP expansion. SQLite tracks successful pages and retries incomplete sources. Local HTML and JSON inventories include duplicates, page issues and timestamped checkpoints. The synthetic pilot matched 30 of 30 rows and reused all three inputs on a second pass. All extracted evidence awaits review. No automatic publication, remote catalog or new daily schedule is active. The app and learner data are unchanged.

### Grammar and dialogue follow-up · 2026-12-19

All 140 Swift tests passed with the ten publisher PDFs, including the 39 mission model answers and invalid input cases. All six Python tests and the unsigned simulator build passed in `bash Scripts/check_ios.sh`. Signed simulator and device builds succeeded. The updated app launched on the iPhone 13 mini. The final stamp flow still needs an end-to-end tap test.

- Each of the 80 Academy topics has a short introductory overview in Turkish, English and German before its first example. Other rule cards use their existing explanation as the overview.
- Kekse and related forms resolve to der Keks with a sentence. Imported complete plural nouns are indexed after exact headwords.
- All 39 turns in the 13 missions now check the current goal, basic plausibility and selected grammar patterns before recording an answer. Unrecognized replies remain editable. This offline heuristic can miss valid alternatives and cannot check all German syntax. The final action closes the keyboard and supplies the weather object when rendering Lumi on the stamp.
- The five preparation terms and three model answers per mission remain static. The daily shelves and phrase library have separate publication schedules.

### Lumi startup · 2026-12-19

- The opening screen places Lumi above the MitKarte name and a progress bar. Localized status text follows list checks, card preparation and session restoration. Missing lists count as checked. The bar measures completed steps rather than elapsed time.
- The guest resume path uses the same screen. The app adds no minimum display time, respects Reduce Motion and defers widget publication and Spotlight indexing until startup finishes.

### iPhone feedback · 2026-12-19

Verification on Xcode 27.3 passed all 138 Swift tests with the ten original word-list PDFs supplied via `MITKARTE_PDFS`, all six Python tests and the unsigned simulator build in `bash Scripts/check_ios.sh`. Both signed builds succeeded. The iPhone 17e simulator reached language selection. The iPhone 13 mini accepted the signed in-place update. After unlocking, the app launched and the app and widget processes were running. The installed personal deck and live sharing remain outside the automated checks.

- The meaning game filters both the prompt and all choices in the active language. Translated landscape PDFs use separate physical columns for German, plural and gloss. A one-time local cache rebuild uses existing files and retains the previous index on failure. Personal cards and review IDs remain intact.
- The card sheet puts the current language first and keeps edits by language. Lookups include Übung, wegen, wirken and selected inflections. Source sentences and corrected grammar prompts supplement offline examples. Coverage depends on local content, installed translation packs and device features.
- The 115 rule cards have a German pattern transformation, Turkish and English example meanings and a plain German paraphrase. Academy groups 80 topics into five-topic steps and prioritizes reviews before the next new topics.
- The profile separates friend requests, sending and received cards from exam settings. Sending still requires choosing a specific contact.
- Exam selection stays local to the shelf. All 25 supported tracks offer five untimed practice sets plus timed short tests. The section sets include speaking, with separate feedback, and track-dependent language or integrated tasks. They are original drills with reduced question counts. Format references include [DTB B2](https://www.telc.net/sprachpruefungen/deutsch/dtb-deutsch-test-fuer-den-beruf/deutsch-test-fuer-den-beruf-b2/), [telc B2+](https://www.telc.net/sprachpruefungen/zertifikatspruefung/deutsch/telc-deutsch-b2-beruf/), [Goethe B2](https://www.goethe.de/ins/de/de/m/prf/gzb2/wi9.html) and [TestDaF](https://www.testdaf.de/de/teilnehmende/der-digitale-testdaf/aufbau-des-digitalen-testdaf).
- Writing checks run locally on submission or timeout. Word count, repetition, punctuation, selected grammar patterns and German prompt cues guide revision. Only closed questions count toward the practice score. Cue matching cannot verify meaning or assign an official grade.

### Learning update · 2026-12-19

Xcode 27.3 passed `bash Scripts/check_ios.sh` with 132 passing Swift tests, one skipped publisher-PDF integration test and six passing Python tests. The signed Debug build launched on iPhone 13 mini. Both processes ran and the app and widget signatures have separate private groups and one matching daily-card group. The signed iPhone 17e simulator build reached language selection twice without the unsigned build’s Keychain warning. The policy, progress and account privacy SQL suites passed in disposable PostgreSQL databases.

- Today opens with the Lumi morning card directly below the compact navigation title, followed by the goal and next action. Lumi prioritizes missed words and due rules, then considers learning goals and active recall below 75% lifetime card accuracy. The daily card presents the next incomplete task. A visible future exam date adds a rolling seven-day plan with mock exams, unfinished skills and light recall on the last two days.
- The library filters by article, level and known word type. Favorites use the optional account sync. Personal card notes live in protected, backup-excluded files per owner, keyed by track and word. They never enter cards, the widget or the sync archive.
- Each of the 250 synonym pairs has two German usage examples and a contrast note. Incorrect cloze answers open the corrected sentence and rule. Missed card drills requeue mistakes until answered correctly or the learner leaves.
- The 7/30-day chart counts distinct answered cards per local day from the start of tracking. Existing period totals still use latest timestamps. Same-day recall resumes the queue and step, and exercise shelves remember the selected item within the same scenario. Audio, unfinished input and exam playback are not replayed.
- Profile groups appearance/weather and Lumi/audio. Listening and speaking hide secondary details in disclosures. Writing and timed drafts defer disk writes for 450 ms and flush on exit or inactivity. Whisper retains the model for up to 90 seconds between turns and releases it on session exit or backgrounding.
- The widget reads the selected language and a built-in noun from a separate shared Keychain group. It prefers a short daily noun, falls back to the active level, then uses its offline rotation. Personal content stays in the app.

### Existing features

- The six-step introduction shows progress and supports Back. The Lumi composer starts collapsed. Expanding or closing it leaves the stored energy choice unchanged. The next exercise appears above a checklist that reflows with screen width and text size.
- The card library shows compact word and meaning rows. Expanding a row reveals pronunciation, examples and actions. Only expanding a row counts as opening a card in this list. Swiping remains available on collapsed rows.
- Synonym practice stacks its mode buttons at larger text sizes. Sprachbausteine options have a 44-point minimum height and expose the selection to VoiceOver.

- Optional exam dates belong to the current track. Profile edits, hides or removes the date. Today uses calendar days and hides past dates. Cloud sync includes the date and visibility.
- Card list swipes and the card menu move words to Completed or Review. Restoring a completed word prioritizes it without resetting its review history. A successful review clears the manual queue entry. The grammar shortcut opens current-level rules with worked examples and a practice question.

- Language is selected once and editable in Profile. The daily checklist opens each skill, suggests the next incomplete step and counts submitted practice independently of scores. A daily speaking prompt accompanies reading, listening and writing. Cards use local examples and installed German translation packs on iOS 18+ when available.
- **Onboarding & Trilingual UI:** First-launch language selector (`TR`, `EN`, `DE`), 6-step interactive card/grammar/speaking intro, guest mode, and CEFR `A1–C2` exam track selector (`~18.6k` lines of Swift across `App/`, `SpeechRuntime/`, `DailyWidget/`, and `Tests/`).
- **Vocabulary & Spaced Repetition:**
  - 105 built-in lexicon entries + FSRS-5 4-step `RecallSession` + `Commute` hands-free audio drill.
  - Offline word lists from the built-in catalogue, searchable by word and meaning.
  - Typed, selected and scanned words require final spelling confirmation. Local lookups include expressions, built-in glosses and matching offline example sentences. On supported devices Lumi fills missing data and estimates the word level. Unknown words can still be entered manually.
  - Camera / photo `NotebookScanner` with Vision face/human rejection and mandatory spelling confirmation.
  - Searchable Phrasebook (`Kalıp cümleler`) and 58+ illustrated `Lumi` idioms & synonyms.
- **Four Exam Skills & Daily Unlocks:**
  - Offline daily course generator (`DailyCourse`), `Lesen` evidence drills, `Hören` (70 base dialogues + exam-pace listen limits + 2-voice TTS `DialoguePlayer`), `Schreiben` (`WritingCheck` + optional `LumiAssistant` rubric), and `Sprechen` (142 MiB offline Whisper Base via `whisper.cpp` v1.8.7 + `SFSpeechRecognizer` fallback + `DEBUG` WER comparison tool).
- **Grammar, News, Weather & System Integrations:**
  - Lumi Academy in the grammar tab offers 15 topics per level from A1 through B2 and 10 each at C1 and C2. Each has five German sentences practiced through choice, word ordering, gap entry and dictation, plus a transfer prompt. Topic progress and FSRS dates sync with the current study book. Free answers use limited pattern checks or optional on-device feedback. No free text or audio is stored by Academy.
  - `Röntgen` grammar cards with 1/3/7/14-day error queue and JSON backup/merge (`ReviewBackup`).
  - RSS news opens on a compact list of up to six linked headlines. Compatible devices can rephrase each item locally. Only feed metadata is fetched.
  - Open-Meteo city weather (configurable during first-launch setup or in `Profil`) driving both `Lumi` outfits (`sweater`, `shirt`, `umbrella`, `scarf`) and `Nachrichten`'s default region.
  - `Tages-Karte` Home/Lock Screen widget, `Almanca artikel bul` AppIntent/Shortcut, and CoreSpotlight noun indexing.
- **Mock exams** use five 8-minute original sets per track, plus the existing B2 telc and professional drills. Reading and listening use answer keys and evidence. Writing is self-assessed. File import and browsing are disabled, preserving existing local files.
- **Supabase Auth, Sync & Social:** Apple and Google sign-in, email/password + OTP/PKCE verification, Keychain `SessionLease` rotation, opt-in 3-way `ProgressSync` (4 MiB limit), guest-to-account import, friend requests, card inbox sharing, and account deletion.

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
- Confirm App Store Connect privacy answers against account, game, learning and optional network features. Verify age rating, third-party content rights, review access, regional availability and legal contact details before public submission.
- Verify widget refresh and display on a signed device. Check memory use on repeated audio turns, interruptions and permission denial.

### Backend & Testing Gaps
- Local tests cover nickname collisions, profile visibility, blocking, reporting and sync. Establish report handling and retention before enabling moderation. Verify reconnect, pass, final results and block cleanup on disposable accounts.
- Confirm cloud sync and private note isolation with separate test accounts. The existing study archive still uses UserDefaults.
- **No ViewModel Unit Tests or Automated CI:** `Package.swift` excludes `App/ViewModels/`, `DeutschMaster.xcodeproj` has no `XCTest` target, and there is no `.github/workflows` CI pipeline yet.

## Card and vocabulary changes at `f9f4e7b`

On 2026-12-18, `bash Scripts/check_ios.sh` passed with Xcode 27.3. The run included 127 passing Swift tests, all 6 Python tests and the unsigned simulator build of the app and widget. The optional `testPublisherFiles` integration test was skipped because `MITKARTE_PDFS` was unset.

The signed Debug build passed signature verification and launched on an iPhone 13 mini running iOS 26.6.1. Both the app and widget processes were running after launch. An iPhone 17e simulator running iOS 27.3 reached the three-language selection screen. The interactive checks in PLAN.md remain open.

The dashboard counts distinct cards opened, answered and completed in the current calendar day, week or month. The latest timestamp per action and card is retained. Restoring a completed card does not erase the action. Older saves have no activity timestamps. The deck links directly to completed cards. Practice uses separate buttons for synonyms, expressions and the personal deck. Sprachbausteine contains 20 texts with 80 questions. Reading lookup includes offline glosses for common connectors and shift vocabulary. Alphabetic A1 and B1 caches rebuild from local PDFs.
