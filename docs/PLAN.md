# Roadmap & Prioritized Backlog (`docs/PLAN.md`)

Keep this backlog ordered by impact. When completing an item, move or update its status in [`docs/STATUS.md`](STATUS.md).

---

- [x] Add native Apple sign-in and Google web sign-in with PKCE. Use server availability for both options, keep email and offline study available.
- [x] Enable Apple for the iOS app and Supabase. Handle already-confirmed accounts without rewriting existing profiles.
- [x] Animate the Today task transition, onboarding, recall steps, progress and button presses. Respect Reduce Motion.
- [x] Archive 1.0 (4) and verify the exported distribution IPA locally while 1.0 (3) awaits review.
- [x] Verify the signed 1.0 (4) app version and running process on the iPhone 13 mini.
- [ ] Install 1.0 (4) in place on the iPhone 14 when reachable. Verify the app version and launch.
- [x] Confirm Google, Apple and email are enabled in live provider settings after Google configuration.
- [ ] Check first and repeat sign-in, cancellation and account deletion for both providers on hardware. Check Apple authorization revocation before store submission.
- [x] Separate daily tasks from the catalog, group study activities, give Games a tab and unify the four skill destinations.
- [x] Add an original three-round word duel with accepted friends. Validate racks, turn order and participant isolation locally.
- [x] Deploy account privacy and word duels. Verify an accepted invite and two alternating moves on the iPhone 13 mini and iPhone 14.
- [ ] Verify reconnect, pass, final results and block cleanup on two phones with disposable accounts.
- [x] Capitalize only the first character of the welcome name using the selected language.
- [x] Present first-run language selection ahead of vocabulary loading, defer speech initialization and verify startup beyond process creation.
- [x] Verify the signed iPhone 14 update reaches the active dashboard using the current launch PID.
- [x] Open voice settings from Today and move the enabled exam countdown below Lumi.
- [x] Distinguish literal word meanings from known idioms in selected examples.
- [x] Add a signed-in password change form above Sign Out and keep recovery available at login.
- [ ] Verify password change and subsequent login with a designated disposable backend account.
- [x] Remove the train mute timer, improve German speech pacing and add offline Lumi lookup.
- [x] Disable sprite hit testing, refresh the 13 flat illustrations and keep complete day ranges in review charts.
- [ ] Verify all three practice tabs with a bottom-row illustration, the first-day chart and German dialogue playback on hardware.
- [x] Offer per-owner daily card counts of 5, 10 and 15 in Profile, independent of the five skills.
- [x] Retire publisher word lists, preserve personal cards and repair gaps in the daily deck.
- [x] Group Academy lessons by grammar topic across A1–C2 and test coverage in TR, DE and EN.
- [x] Check the built-in catalogue contract and add original examples for der Unfall and abnehmen.
- [ ] Expand the original offline lexicon with reviewed senses and examples. Record origin and reuse rights before adding external material.
- [x] Profile returning B2 guest startup and defer offscreen Today sections. Verify Lumi remains first in the simulator.
- [ ] Profile the first launch after installation separately from relaunches, including simulator load and OS startup.
- [ ] If the long launch screen recurs on hardware, capture a device launch trace including time before App.init.
- [x] Build 16 original workplace cloze texts with 64 level-checked items and tr/en/de topic labels across A1–B2.
- [x] Add two original full DTB B2 Beruf exams with timed sections, one-play listening, local resume, independent scoring and paired speaking prompts.
- [ ] Run both papers with a German instructor and a pair of B2 learners to calibrate difficulty, device speech timing and writing rubrics.
- [x] Add two original DTB B2 Beruf practice sets and a local text-only topic counter.
- [ ] Review topic coverage from a permitted text-only sample before considering any external media. Test audio and writing feedback on a device.
- [x] Document the [content engine proposal](CONTENT_ENGINE.md), including source boundaries, review and delivery.
- [x] Pilot local extraction against 30 labeled rows from an editorial PDF, a scanned page and an image. Check duplicate runs and source locations.
- [x] Checkpoint local sources and expand ZIP documents with duplicate detection.
- [ ] Add review decisions, rights verification and deterministic bundle generation.
- [ ] Trial a reviewed seven-day bundle of 14 dialogue examples for “Gemeinsam etwas planen” before rolling out other sections. Verify offline use and progress preservation.

- [x] Show short three-language introductions before Academy examples and resolve explicit noun plurals including Kekse.
- [x] Validate mission replies before advancing or issuing a stamp. Check the last turn with short time expressions and invalid input.
- [ ] Review false positives and additional valid German alternatives in free-form mission replies on iPhone.
- [x] Put the Lumi morning check-in first in Today, above the daily goal and study recommendations.
- [x] Replace the opening spinner with Lumi and progress based on local vocabulary preparation. Reuse it for guest resume.
- [x] Fix translated PDF column alignment and filter the meaning game in all three languages. Cover the reported fragments and correctly paired translations with regression tests.
- [x] Add localized example meanings, German transformations, ordered Academy units and the remaining C1/C2 lessons.
- [x] Separate friends and card sharing from exams, add local writing feedback and offer all-section practice for each supported track.
- [ ] Check the migrated vocabulary cache, language switching with personal edits and long mock forms on a small iPhone. Compare additional task variants with each provider before offering full-length timed simulations.
- [x] Add built-in timed mini tests across levels, retire booklet imports, add daily speaking and route the daily checklist to the next exercise.
- [ ] Verify on device with installed and missing language packs, RSS without Apple Intelligence and a second test account after applying `Backend/friends.sql`.

- [x] Add per-track exam countdown, reversible card swipes, a focused repeat deck and same-level grammar cards.
- [ ] Device checks for swipe actions near the back gesture, date picker, countdown visibility and VoiceOver card menus.

## P0 — Working Tree Cleanup & Fast Bug Fixes (Completed)

- [x] **Lumi Academy through C2**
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
  - *Done:* Active audio playback configures `AVAudioSession` `.playback` (when not recording), and `SpeakingRecorder` restores `.playback` after releasing the microphone.

---

## P1 — `Nachrichten` Redesign, Performance & Storage Architecture

- [x] **Redesign `Nachrichten` as a Copyright-Safe, RSS-Only Single-Page Digest**
  - *Files:* `App/Services/NewsFeed.swift`, `App/Views/News.swift`, `App/Views/RegionalNews.swift`, `Tests/UpdateTests.swift` (removed `App/Views/NewsReader.swift`).
  - *Done:* `Nachrichten` now renders a single-page RSS-only digest with a 15-minute in-memory cache, `GermanFeed.region(for: WeatherPlace?)` auto-region defaulting across DE/EN/TR Bundesland names, zero raw snippets or persisted article text, local `Lexicon` headline keyword cards, `StudyText` + TTS, and direct Safari `Link` source attribution.
- [x] **Unified First-Launch Setup (Language → Level/Exam → Optional City)**
  - *Files:* `App/DeutschMaster.swift`, `App/Views/WeatherSettings.swift`, `App/Localizable.xcstrings`.
  - *Done:* Extracted reusable `CitySearchContent` and added an optional, skippable `03 / Şehir` step in `Selector` so language, level/exam, and city are configured up front for both `Lumi` weather outfits and `Nachrichten` region defaulting.
- [x] Add 450 ms draft persistence delays and flush pending changes at lifecycle boundaries.
- [x] Cache the Whisper decoder during speaking and comparison sessions and release it after inactivity.
- [x] Exclude downloaded WordLists and existing PracticePapers folders from iCloud backup.
- [x] Add favorites, private notes, library filters, same-day recall and shelf resumption, a seven-day exam plan, adaptive Lumi suggestions and daily review history.
- [x] Add German contexts and usage notes for all 250 synonym pairs. Expand corrections on cloze errors and repeat missed cards.
- [x] Split profile settings into subpages and simplify the listening and speaking controls.
- [ ] Evaluate moving the main archive from UserDefaults to atomic files with a backward-compatible migration.
- [ ] Measure repeated Whisper latency, memory pressure and draft recovery on device. Check same-day resume and chart selection with VoiceOver.

---

## P2 — App Store Readiness & Supabase Hardening

- [x] Implement block, unblock and card reporting, exact nickname lookup, confirmation collision handling and indexes. Test the migration locally.
- [x] Apply `Backend/social_hardening.sql` after the privacy rollout. Verify trigger privileges, RLS and indexes. Check SMTP and allow the exact app callback.
- [ ] Verify recovery email delivery and the return to MitKarte with a disposable account. Monitor monthly egress and database size during the pilot.
- [ ] Define review and deletion procedures for reports.
- [x] Declare optional account and progress data in the privacy manifest.
- [x] Add an offline privacy policy, publish trilingual support and privacy pages, and prepare localised TestFlight and App Store copy.
- [x] Archive 1.0 (3), export an Apple Distribution IPA and verify signatures, profiles, dSYM UUIDs and localizations.
- [x] Create the MitKarte app record and upload 1.0 (3) for TestFlight using Xcode Organizer.
- [x] Verify TestFlight processing and capture six store screenshots per language in isolated guest simulator sessions.
- [x] Create internal and external groups and verify the external invitation limit of 20.
- [x] Save trilingual TestFlight metadata, build test instructions, review notes and the private review contact in App Store Connect.
- [x] Confirm 1.0 (3) is assigned to MitKarte Arkadaşlar and submitted to TestFlight App Review.
- [ ] After Apple approval, verify external distribution, the capped invitation and installation via TestFlight.
- [ ] Confirm the App Store privacy answers, age rating, content rights, review access and availability before a separately authorised public submission.
- [x] Share only the UI language and built-in noun ID with the widget via a dedicated Keychain group.
- [ ] Check the Home Screen widget after language, track, day and account changes on a signed device.

---

## P3 — Testing, CI/CD & Product Expansion

- [ ] **Add GitHub Actions CI & iOS Simulator XCTest Target**
  - *Files:* `.github/workflows/ci.yml`, `DeutschMaster.xcodeproj`, `Tests/`.
  - *Done when:* Every push/PR runs `Scripts/check_ios.sh` + local PostgreSQL SQL policy/progress tests, and an Xcode unit test target covers `@MainActor` `ViewModels` (`StudyStore`, `SpeakingRecorder`, `DialoguePlayer`).
- [ ] **Expand Built-In Core Lexicon & Content QA**
  - *Files:* `App/Models/Content.swift`, `App/Models/LessonLibrary.swift`, `Tests/LearningLibraryTests.swift`.
  - *Done when:* Built-in offline starter lexicon grows beyond 97 entries across A1–C2 so users have deeper out-of-the-box pools before downloading external PDFs, with editorial review of exam formats.
- [ ] **Universal iPad Layout**
  - *Files:* `DeutschMaster.xcodeproj` (`TARGETED_DEVICE_FAMILY = "1,2"`).
  - *Done when:* Verify iPad split and sheet layouts for built-in mock exams.

## Device checks for the card and vocabulary changes

- [x] Add Back and progress to the introduction, collapse the initial Lumi composer, prioritize the next task and make card rows expandable.
- [x] Adapt the daily checklist, synonym modes and grammar answer buttons for larger text. Verify the language selector launches in the iPhone 17e simulator.
- [ ] Check the six-step tour, VoiceOver selections and large text on a small screen. Confirm that scrolling past a card leaves its opening count unchanged and expanding it counts once per day.
- [x] Run Swift and Python tests for `f9f4e7b` and check the 20-text, 80-question grammar inventory.
- [x] Build the simulator app and widget, verify the signed device build and launch on iPhone 13 mini.
- [x] Run `testPublisherFiles` with `MITKARTE_PDFS` pointing to the ten original PDFs.

- Check switching between all three practice modes on a small iPhone, including B2.
- Verify the original A1 and B1 PDFs against the rebuilt lists and check that lesson labels and clipped fragments are absent.
- Test opening, answering, completing and restoring cards across calendar boundaries and syncing two devices. Check offline lookup of “Wegen” and all 20 grammar texts.
