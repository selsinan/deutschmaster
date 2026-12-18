# UI/UX Architecture, Components & Accessibility (`docs/uiux.md`)

Read alongside [`docs/BRAND.md`](BRAND.md) whenever building or editing views in `App/Views/` or `DailyWidget/`.

## 1. Navigation & Screen Architecture

- **Root State Machine (`DeutschMaster.swift`):**
  1. `store.starting` → `ProgressView()` while Keychain session restores.
  2. `!languageChosen` → `LanguageStart` (`EN` / `TR` / `DE` full-screen picker).
  3. `!store.active` → `Start` (6-step interactive onboarding or `AccountView` login/signup).
  4. `store.track == nil` → `Selector` (2-step CEFR level → exam track picker).
  5. `MainTabs(track:)` (`.id(track.key)` resets navigation state cleanly on track switch):
     - **Tab 1 — `Bugün` (`Dashboard`):** `Morning` Lumi check-in, due grammar rules, Hero daily-goal card (`Günün kartları`), Mock Exams, Cards/News shortcuts, Redemittel, `Sprachbausteine`, and the 4 exam skills (`Lesen`, `Hören`, `Schreiben`, `Sprechen`).
     - **Tab 2 — `Hayat ve Sınav` (`Decks`):** Full study catalog + 12 `Alltags-Karten` missions.
     - **Tab 3 — `Röntgen` (`GrammarHome`):** Grammar diagnostics, rules, and error-notebook drills.
     - **Tab 4 — `Profil` (`ProfileView`):** Cloud sync / guest import, stats, `Gelenler` inbox (with tab badge `mail.count + pending.count`), language & theme pickers, Lumi tone, German TTS voice/speed, weather city, JSON error-notebook backup, support, and account deletion.

## 2. Core SwiftUI Layout Primitives

Reuse existing view modifiers and containers instead of inventing one-off paddings or backgrounds:

- **`Page { ... }` (`App/DeutschMaster.swift`):** Standard scrollable screen wrapper (`ScrollView` → `VStack(alignment: .leading, spacing: 18)`, `maxWidth: 640`, `.padding()`, `.background(StudyBackground())`). Keeps line lengths readable across iPhone sizes and future iPad widths.
- **`.panel()` (`App/DeutschMaster.swift`):** Standard surface card (`maxWidth: .infinity, alignment: .leading`, `padding(18)`, `Color(uiColor: .secondarySystemGroupedBackground)` in `RoundedRectangle(cornerRadius: 22)`).
- **`.cardStack()` (`App/Views/CardDetail.swift`):** Layered 3-card deck illusion built on `.panel()` with offset indigo-tinted backing cards (`allowsHitTesting(false)`) for flashcards.
- **`.primaryAction()` (`App/DeutschMaster.swift`):** Primary CTA style (`.borderedProminent`, `.controlSize(.large)`, `.buttonBorderShape(.capsule)`).
- **`.studyList()` (`App/Views/Appearance.swift`):** Standard `List` modifier (`scrollContentBackground(.hidden).background(StudyBackground())`) so grouped lists inherit the user's selected `StudyTheme`.
- **`Reactions` Top Banner (`App/Mascot/Lumi.swift`):** Global non-blocking toast (`safeAreaInset(edge: .top)`, `.regularMaterial`, `allowsHitTesting(false)`) triggered via `store.react(mood, text)` and auto-dismissed after 3s.

## 3. Domain UI Components

- **`StudyText` & `Passage` (`CardDetail.swift`, `Skills.swift`):**
  - Wraps non-scrolling `UITextView` so any German passage supports **single-word tap** AND **multi-word text selection → "Kartlara ekle"** custom `UIMenu` action, opening `CardEditor` in a `.medium`/`.large` sheet with the source sentence attached as `context`.
  - Use `StudyText` for all German reading passages, example sentences, news summaries, and Lumi explanations.
- **`ExerciseShelf` (`ExerciseShelf.swift`):**
  - Unified container for `Lesen`, `Hören` (dialogues & clips), and `Schreiben`. Builds only the active exercise, provides the searchable `Alıştırmalar` / `Öğrendiklerim` sheet, `Öğrendim` teal archive CTA, `Yeniden dene`, and `Sonraki`.
- **`Booklet` & `PaperPage` (`Booklet.swift`, `ExamShelf.swift`):**
  - Dual-mode exam reader: reflowed phone-width `Metin` view (`ExamReading`) vs single-page `PDF` (`PaperPage` isolates a single copied `PDFPage` so users cannot accidentally scroll to the answer key during a timed exam).
- **`QuietButton`:**
  - Toggles 15-minute in-app silent mode (`store.silentUntil`, stopping TTS immediately). Must remain accessible in toolbars on audio-heavy screens (`Dashboard`, `Sprechen`, `TimedMock`, `Commute`, `Profil`).

## 4. Accessibility, Ergonomics & Motion Standards

Every new or modified view must uphold these rules:

1. **44×44 pt Minimum Hit Targets:** Icon-only buttons (speaker `Dinle`, eye toggle, page chevrons, stop audio, remove chip) must have `.frame(width: 44, height: 44)` (or `minWidth: 44, minHeight: 44`) and an explicit localized `.accessibilityLabel(...)`.
2. **VoiceOver Support:**
   - Decorative art (`Lumi`, `Illustration`, notebook bounding-box `Canvas`) uses `.accessibilityHidden(true)`.
   - Auto-collapsing UI (such as `Morning` Lumi chat replies in `Companion.swift`) **must not** auto-hide when `@Environment(\.accessibilityVoiceOverEnabled)` is `true`.
   - Inline diff strings (`marked(turn)`) provide `.accessibilityLabel(Text(turn.correction))` so VoiceOver reads the clean corrected German sentence rather than garbled fragments.
   - Multi-part status bars (`SectionBar` in `TimedMock.swift`) combine children and expose a single natural-language `.accessibilityLabel`.
   - Custom toggle chips/swatches (`BackgroundPicker`, `LanguageStart`, `NotebookScanner` tokens) set `.accessibilityAddTraits(.isSelected)` when active.
3. **Dynamic Type & Reflow:**
   - Never hardcode fixed heights on text containers; use `.fixedSize(horizontal: false, vertical: true)` where multi-line wrapping is needed.
   - Switch horizontal badge+title rows to `VStackLayout` via `AnyLayout` when `dynamicTypeSize.isAccessibilitySize` is active (see `Booklet.swift`).
   - Use `ViewThatFits(in: .horizontal)` for action bars that may overflow in German/Turkish or large fonts (see `NewsReader.swift`).
4. **Reduce Motion:**
   - Respect `@Environment(\.accessibilityReduceMotion)`—pass `nil` instead of `.spring(...)` / `.easeInOut(...)` when `reduceMotion` is `true`.
5. **Input Ergonomics:**
   - German study inputs (`CardEditor`, `RecallSession`, `Writing`, `SpeakingStudio`, `Morning`) must set `.autocorrectionDisabled()` so the user's Turkish/English iOS keyboard does not mangle German words.
   - Account fields (`email`, `nick`, `password`) set `.textInputAutocapitalization(.never)`, `.autocorrectionDisabled()`, and appropriate `.textContentType(...)` (`.username`, `.emailAddress`, `.oneTimeCode`, `.password`, `.newPassword`).
