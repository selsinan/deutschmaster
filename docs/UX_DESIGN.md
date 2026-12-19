# MitKarte UX & Design Audit (`docs/UX_DESIGN.md`)

Structured in three Mobbin-style layers — **Screens**, **UI Elements**, and **Flows** — grounded in MitKarte's actual SwiftUI codebase (`App/`, `DailyWidget/`). Every issue cites the exact file/symbol and proposes an actionable improvement that preserves MitKarte's calm, offline-first, exam-focused identity (`docs/BRAND.md`, `docs/uiux.md`).

---

## Current navigation decisions

Use the [iOS navigation guidance](https://developer.apple.com/videos/play/wwdc2022/10001/) and the [current tab map](uiux.md) when applying this audit. The [Duolingo flow index](https://mobbin.com/apps/duolingo-ios-688f6e68-12be-4b63-80b7-8377c8482911/f76880b7-ae51-40ca-afa0-83de574bd138/flows) separates lessons from practice. The [Babbel flow index](https://mobbin.com/apps/babbel-ios-024a4727-2f5b-41ec-9a08-0779d4000244/df064f97-e2a2-4359-a090-5388edcec76c/flows) groups games and its magazine under Explore. MitKarte gives games their own tab in response to findability feedback. The review covered public screens, available previews and the flow index.

| User intent | Entry point | Expected behavior |
| --- | --- | --- |
| Resume today | Bugün → next task | Open the activity directly and retain the other tabs’ positions. |
| Read news or find an exam | Çalışma → Haberler or Deneme sınavları | Each has one permanent entry. A scheduled mock can also open from the plan. |
| Play or review expressions | Oyunlar → Eş anlamlılar ve deyimler | Show all solo games in two groups with a short instruction each. |
| Play with a friend | Oyunlar → Kelime düellosu | Choose an accepted friend, confirm the invite, then take turns. |
| Review language structure | Dil bilgisi → Dil bilgisi ve kelime | Show cloze practice before the level map. |

## 1. Screens (Ekran Envanteri — Taksonomi ve İyileştirmeler)

Organized by standard mobile screen taxonomy (`New User Experience`, `Account Management`, `Communication`, `Social`, `Content`, `Actions`, `Data`, `Utility`; `Commerce & Finance` is intentionally omitted for free `v0.2.0`).

### 1.1 New User Experience
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Welcome & Get Started** | `LanguageStart` (`App/Views/Appearance.swift`) | Clean 3-language radio list (`EN`/`TR`/`DE`); no setup step counter. | Add subtle step progress across `LanguageStart → Start → Selector`. |
| **Guided Tour & Tutorial** | `Start` (`App/Views/Start.swift`) | 6-step interactive preview (`die Karte`, `das Brötchen`, `bezahlen`, `Röntgen`, `Mit Karte, bitte!`). Missing Back button and `X / 6` indicator. | Add compact progress bar + Back navigation. |
| **Account Setup** | `Selector` (`App/DeutschMaster.swift`) | 3-step `01 / Seviye` → `02 / Sınav` → optional `03 / Şehir`. B2 exam rows lack 1-line distinction subtitles. | Add 1-line tags under B2 options (*Genel B2*, *Mesleki B2 · BAMF*, *Mesleki B2+*). |
| **Signup & Verification** | `AccountView` (`App/Views/Accounts.swift`) | Email/password + 6–10 digit OTP code + PKCE deep-link fallback. `"Çevrimdışı çalış"` sits as low-contrast plain text. | Style `"Çevrimdışı çalış"` as a clear bordered secondary button. |

### 1.2 Account Management
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Login & Forgot Password** | `AccountView`, `PasswordReset` (`App/Views/Accounts.swift`) | Clean segmented Login/Signup + modal `PasswordReset` with OTP/PKCE support. | Add Sign in with Apple (`PLAN.md` P3) alongside email/password. |
| **My Account & Profile** | `ProfileView` (`App/Views/Companion.swift`) | Single long `List` mixing cloud sync, stats, inbox, appearance, voice, weather, dialogues, JSON backup, support, and account deletion. | Split `Ses ve Görünüm` and `Veri ve Yedekleme` into focused sub-pages. |
| **Settings & Preferences** | `CloudSettings`, `WeatherSettings`, `VoiceSettings`, `ReviewBackupSection` | Clean modular sections; `CloudSettings` handles 3-way conflict dialogs well. | Keep grouped under `Profil` sub-sections with clear status subtitles. |
| **Delete Account** | `ProfileView` confirmation dialog (`App/Views/Companion.swift`) | Destructive confirmation calling `delete_my_account` RPC and wiping local keys. | Verified & compliant with App Store account deletion rules. |

### 1.3 Communication (System & Feedback States)
| Category | MitKarte Surface (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Acknowledgement & Success** | `Reactions` top toast (`Lumi.swift`), `Stamp` (`MissionView`, `RecallSession`) | Warm Lumi toast (3s auto-dismiss) + teal `Stamp` on completion. | Consistent across all session completions. |
| **Confirmation** | `.confirmationDialog` (`TimedMock`, `SpeakingStudio`, `CloudSettings`, `ProfileView`) | Clear destructive/consent confirmations (including per-clip Apple Speech consent). | Keep native `.confirmationDialog` for irreversible or privacy-sensitive actions. |
| **Empty State & Error** | App-wide (`ExerciseShelf`, `Cards`, `RegionalNews`, `Accounts`) | Mix of plain `Text(...)` and `ContentUnavailableView`. | Standardize empty states on iOS 17 `ContentUnavailableView` with a clear next CTA. |
| **Loading & Permission** | `SpeakingStudio`, `NotebookScanner`, `RegionalNews` | Inline `ProgressView()`, microphone/camera/speech permission prompts + `"Ayarları aç"` link on denial. | Add concise pre-permission explanation before first microphone/camera prompt. |

### 1.4 Social
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Friends & Inbox** | `Inbox` (`App/Views/Accounts.swift`) | Nickname search, send/accept friend request, shared card inbox. Missing decline/unfriend, block user, and report card flows. | Add Decline, Unfriend, Block, and Report (`PLAN.md` P2 — App Store Guideline 1.2). |
| **Achievements & Awards** | `Stamp` (`MissionView`, `RecallSession`) | Weekly mission stamps (`Bu hafta X damga`) without punitive streaks. | Surface `X / 12 damga` progress badge in Tab 2 `Alltags-Karten`. |

### 1.5 Content
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Browse & Discover** | StudyHub, Games | Shared icon and text rows with optional guidance. | Keep the 12 everyday dialogues together and show progress on their entry. |
| **Class & Lesson Detail** | `ExerciseShelf`, `ListeningStudio`, `WritingStudio`, `MissionView`, `Booklet`, `RegionalNews` | Strong `StudyText` tap-to-add-card, `Metin`/`PDF` reflow, and RSS-only `Nachrichten`. `MissionView` prep speaker buttons lacked `44×44` hit targets. | Fix `MissionView` `44×44` speaker buttons (**Quick Win**); debounce `Writing` draft saves (`PLAN.md` P1). |

### 1.6 Actions
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Search & Select** | `Library` (`Cards.swift`), `WordListLibrary`, `NotebookScanner` | Full `CardDetail` inline in `Library` makes 500+ word lists tall. `NotebookScanner` batch token grid + canvas highlight works well. | Use compact list rows in `Library` expanding/pushing to full `CardDetail`. |
| **Set & Share** | `CardEditor`, `ReviewBackupSection`, `MissionView` `ShareLink` | Strong spelling verification (`WordCheck` + `LumiAssistant`) and JSON backup export/merge. | Reuse `der`/`die`/`das` color capsules consistently across editor & chips. |

### 1.7 Data
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Dashboard** | Dashboard | Compact Lumi, daily action and progress. | Keep generic catalog links in their owning tabs. |
| **Progress & Recall** | `RecallSession`, `GrammarHome`, `DTBReview`, `TimedMock` | `RecallSession` swipe gesture was bound only to `Text(prompt)` and FSRS buttons didn't preview next intervals. | Attach swipe to full `.cardStack()` and show computed FSRS interval on each rating button (**Quick Win**). |

### 1.8 Utility
| Category | MitKarte Screen (`Source`) | Current UX & Identified Issues | Planned Improvements |
| :--- | :--- | :--- | :--- |
| **Audio Player** | `DialoguePlayer` (`ListeningStudio`), `ExamAudio` (`TimedMock`), `Commute` | 2-voice German TTS + `.playback` session category. | Add turn scrubber in `ListeningStudio` Study mode. |
| **Audio Recorder** | `SpeakingRecorder` (`SpeakingStudio`) | 16 kHz offline Whisper + per-clip Apple fallback + live timer. | Add live mic level bar while recording + session-scoped Whisper cache (`PLAN.md` P1). |
| **Widgets & Shortcuts** | `TagesKarte` (`DailyWidget`), `ArticleLookup` | Interactive flip widget + Siri intent + CoreSpotlight. Missing App Group sync with in-app language/track. | Add App Group sync (`PLAN.md` P2); evaluate **Live Activities / Dynamic Island** for `TimedMock` countdown & `Commute`. |

---

## 2. UI Elements (Arayüz Bileşenleri & Tasarım Sistemi Tutarlılığı)

| Element | Where Used | Current State & Gaps | Improvement Rule |
| :--- | :--- | :--- | :--- |
| **Page and panel** | DeutschMaster.swift | Shared layout for tasks and cards. | Group secondary actions and use native lists for navigation. |
| **`LanguagePicker`** | `Cards`, `CardEditor`, `GrammarHome`, `PhraseLibrary`, `RecallSession`, `Commute`, `ProfileView` | Duplicated as a full-width segmented control inside 6 study screens, competing with primary content. | Keep `LanguagePicker` in `LanguageStart` and `Profil → Görünüm` (and optionally as a compact toolbar globe menu on study screens) instead of occupying top body space. |
| **Primary CTA (`.primaryAction()`)** | App-wide | Capsule `.borderedProminent` buttons work well, but in `Dashboard` (`Morning` + Hero + `Yanlışları tekrarla`) and `SpeakingStudio`, multiple actions compete for attention. | Enforce **one** `.primaryAction()` per screen state; secondary actions use `.bordered` or `.borderless`. |
| **Progress & Completion Indicators** | `Dashboard`, `RecallSession`, `ListeningStudio`, `TimedMock` | Mix of linear `ProgressView`, `X / Y` text, `checkmark.circle.fill`, and `checkmark.seal.fill`. | Standardize: `.indigo` for in-progress, `.teal`/`.green` for completed, `.orange` for over-target time, `.red` for `< 2 min` warning or errors; always pair with `.monospacedDigit()`. |
| **Article & POS Badges** | `CardDetail`, `TagesKarte` | `der` (`.blue`), `die` (`.pink`), `das` (`.green`), `PL` (`.orange`) are strong and recognizable. | Reuse the exact same article color capsules inside `RecallSession` choices and `Nachrichten` `Bugünün kelimeleri` chips. |
| **Audio Controls (`Dinle` / `QuietButton`)** | `CardDetail`, `MissionView`, `RegionalNews`, `SpeakingStudio` | Mostly `44×44` with labels, except `MissionView` prep phrases (`L24-28`) and some inline `Button("Dinle")` links. | Extract a single reusable `SpeakButton(text:slow:)` component with `44×44` hit target, speaking state indicator, and localized `.accessibilityLabel`. |
| **Empty, Loading & Error States** | App-wide | Mix of plain `Text(...)`, `ProgressView()`, and occasional `ContentUnavailableView` (`ExerciseShelf`). | Standardize empty states on iOS 17 `ContentUnavailableView` with a clear next action (e.g., empty `Kartlar` filter → *"Kart ekle"*; offline `Nachrichten` → *"Yeniden dene"*). |

---

## 3. Flows (Kullanıcı Akışları — MitKarte Haritası)

Adapted from modern language-learning flow architecture (e.g., Duolingo's clear flow separation) while **strictly filtering out** manipulative or irrelevant flows that conflict with MitKarte's calm exam-prep identity.

### 3.1 Included & Prioritized MitKarte Flows

#### A. Onboarding
1. **Choosing UI Language (`LanguageStart`)** — `TR` / `EN` / `DE`. *(Exists)*
2. **Choosing a Learning Goal (`Start` step 0)** — `Günlük hayat` / `Sınav hazırlığı` / `Temel gramer`. *(Exists)*
3. **Completing the First Mini-Lesson (`Start` steps 1–6)** — 3 cards → Grammar X-Ray → `Mit Karte, bitte!` audio → Stamp. *(Exists; add step counter + Back)*
4. **Choosing Level, Exam & City (`Selector` steps 01–03)** — CEFR `A1–C2` → Exam track → Optional city (powers Lumi + `Nachrichten`). *(Exists; add B2 exam distinction subtitles)*
5. **Creating an Account vs Guest Mode (`AccountView`)** — Offline guest entry or email/password + OTP/PKCE signup. *(Exists)*
6. **Add a Widget Prompt *(Gap — High Value)*** — After completing the first `Günün kartları` session, show a 1-time dismissible tip explaining how to add the `Tages-Karte` Lock/Home Screen widget.

#### B. Home (`Bugün`) & Track Switching
1. **Daily Check-In (`Morning` + `Lumi`)** — Mood/energy pace (`5 dk` / `15 dk` / `25 dk`) + inline German correction diff + weather outfit. *(Exists; collapse by default after check-in or keep compact above Hero)*
2. **Daily 5-Task Overview (`Dashboard` Hero)** — Active scenario switcher (`Senaryo X / Y` or `Bugünün yeni alıştırması`) + `0 / 5` goal + `Günün kartları`. *(Complete. All five controls use the selected language.)*
3. **Switching Course / Exam Track (`Selector` via `Profil → Sınav değiştir`)** — Isolated progress per `level:exam`. *(Exists; consider a quick track pill in `Dashboard` header)*

#### C. Starting & Completing a Study Session (Core Loops)
1. **Daily Flashcard Recall (`RecallSession`)** — Preview → Reflex → Cloze → Active Recall → FSRS-5 4-grade rating → `Stamp`. *(Exists; widen swipe target + show next interval on rating buttons)*
2. **Reading Comprehension (`Lesen` via `ExerciseShelf`)** — Passage (`StudyText` tap-to-add-card) → Questions → Evidence check → `Öğrendim` archive. *(Exists)*
3. **Listening Dialogue (`Hören` via `ListeningStudio`)** — Study vs Exam-pace mode → 2-voice TTS (`DialoguePlayer`) → Answers → Per-question evidence line replay. *(Exists)*
4. **Writing Practice (`Schreiben` via `WritingStudio`)** — Prompt + Redemittel → Draft (`WritingCheck`) → Optional `Lumi` 4-criteria rubric → Self-check → Complete. *(Exists; debounce saves)*
5. **Speaking Round (`Sprechen` via `SpeakingStudio`)** — Topic → Opening timed recording (Whisper offline / Apple fallback) → 2 Lumi follow-up turns → Timing + Grammar + Format feedback. *(Exists; add mic level meter & Whisper session cache)*
6. **Roleplay / Everyday Mission (`Alltags-Karten` via `MissionView`)** — 5 prep phrases → 3-turn roleplay → Natural model comparison → Shareable `Stamp`. *(Exists; fix 44×44 speaker buttons)*
7. **Explain My Answer (`Röntgen` / `XRay` & `Lumi`)** — Inline `Röntgeni aç` on card/grammar mistakes + `"Lumi’ye sor"` on news/general questions. *(Exists; surface `"Neden yanlış?"` consistently on every wrong answer)*
8. **Reporting a Content Issue (`Support.mail`)** — Per-card `"Kartta hata bildir"` mailto link (`Cards.swift:38`). *(Exists)*

#### D. Mock Exams (`Deneme sınavları`)
1. **8-Minute Quick Mock (`ShortMock`)** — Offline B2 mini-exam with 1-play TTS audio and instant check. *(Exists)*
2. **Importing Licensed Booklet (`ExamShelf`)** — Multi-select PDF + up to 12 MP3s via Files (or `import_telc.py`). *(Exists)*
3. **Timed Exam Execution (`TimedMock`)** — Section start → Countdown → `Metin`/`PDF` toggle + `Aa` font menu → `Yanıtlar` sheet → Section lock → Final score + `DTBReview` 240-pt rubric. *(Exists)*

#### E. Practice Hub (`Kartlar`, `Röntgen`, `Oyunlar`, `Nachrichten`)
1. **Mistakes Queue (`Yanlışları tekrarla` + `Hata defteri`)** — Failed words + 1/3/7/14-day grammar rule queue. *(Exists)*
2. **Vocabulary** — Browse the deck, review completed cards or scan notebook pages with spelling review. Publisher PDF lists have been retired.
3. **Games (`Glücksrad`, `Artikel`, `Edatlar`, `Fiil çekimleri`, `Synonyme & Deyimler`)** — Bite-sized drills with illustrated Lumi idioms. *(Exists)*
4. **RSS News Digest (`Nachrichten`)** — Weather-linked region → Copyright-safe single-page RSS digest → Tap words / `Bugünün kelimeleri` → Safari source links. *(Exists)*

#### F. Profile, Social & Settings
1. **Cloud Sync & Conflict Resolution (`CloudSettings`)** — Opt-in 3-way sync, `Bu cihaz` vs `Bulut` conflict dialog, one-time guest progress import. *(Exists)*
2. **Friends & Shared Card Inbox (`Inbox` in `Accounts.swift`)** — Search by nickname → Send/Accept request → Share card → Save to deck. *(Exists; **Gap:** add Decline request, Unfriend, Block user, Report card for App Store Guideline 1.2)*
3. **Appearance, Voice, Weather & Backup (`ProfileView`)** — Language, 5 themes, Lumi tone, German voice/speed, Open-Meteo city, JSON error-notebook export/merge. *(Exists)*
4. **Auth & Account Lifecycle** — Login, Password Reset (OTP/PKCE), Logout, Logout Everywhere, Permanent Account Deletion (`delete_my_account`). *(Exists)*

#### G. System Integrations (iOS Ecosystem)
1. **Widgets (`TagesKarte`)** — Interactive Home/Lock Screen daily article flip card. *(Exists; **Gap:** add App Group to sync chosen language & active track)*
2. **Shortcuts & Spotlight (`ArticleLookup`)** — Siri `"Almanca artikel bul"` intent + CoreSpotlight built-in noun search. *(Exists)*
3. **Live Activities & Dynamic Island *(Future Opportunity)*** — Show live countdown timer during `TimedMock` sections and active audio controls during `Commute` hands-free mode.

### 3.2 Intentionally Excluded Flows (MitKarte Anti-Patterns)
To keep MitKarte calm, private, and exam-focused (`docs/BRAND.md`), the following gamification/monetization flows are **deliberately excluded**:
- **Shop, Gems, Energy/Hearts, Timer Boosts** (no artificial lockouts when making mistakes).
- **Streak Anxiety / Friend Streaks / Paid Streak Freezes** (daily `0 / 5` goal and weekly mission stamps replace punitive streaks).
- **Public Leaderboards, Social Feed, Likes & Comments** (social stays strictly private 1-to-1 card sharing between accepted friends).
- **Aggressive Multi-Tier Paywalls & Nudges** (v0.2 is free; any future monetization must stay transparent and non-coercive).

---

## 4. Recommended Design Implementation Order

1. **Quick Wins (High Impact, Low Risk):**
   - Fix `MissionView` `44×44` speaker buttons & accessibility labels.
   - Remove redundant inline `LanguagePicker()` from study screens (`Cards`, `GrammarHome`, `PhraseLibrary`, `RecallSession`).
   - Keep daily tasks in the dashboard and catalog entries in the study, grammar and games tabs.
   - Widen `RecallSession` article drag target to the full card surface and display FSRS next-interval labels on rating buttons.
2. **Structural UX Upgrades:**
   - Compact/collapsible `Morning` check-in on `Dashboard` so the primary Hero CTA (`Günün kartları`) sits above the fold.
   - Compact `Library` card rows in `Cards.swift` for fast scanning of 500+ imported words.
   - Split `ProfileView` into cleaner sub-sections and add the post-onboarding `Tages-Karte` widget discovery tip.
3. **Platform & Compliance Flows:**
   - Complete social moderation flows (Decline/Unfriend/Block/Report) in `Accounts.swift` + `Backend/`.
   - Sync `TagesKarte` widget with in-app language/track via App Group; evaluate Live Activity for `TimedMock`.
