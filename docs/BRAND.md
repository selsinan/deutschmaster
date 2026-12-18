# Brand, Visual Identity & Voice (`docs/BRAND.md`)

For SwiftUI layout primitives, component APIs, and interaction rules, also read [`docs/uiux.md`](uiux.md).

## 1. Brand Identity

- **Name & Tagline:** **MitKarte** · *Mit Karte, bitte!*
- **Positioning:** Calm, practical, exam-aware German study companion built around everyday cards, real life scenarios in Germany, and structured CEFR (A1–C2) practice—without gamified guilt, streak anxiety, or false "official score" promises.
- **Languages:**
  - UI copy lives in **Turkish (`tr`, source)**, **English (`en`)**, and **German (`de`)**.
  - German learning material (cards, dialogues, exam tasks, Lumi's in-role German replies) stays in authentic German (`Sie` register in exam/formal scenarios).

## 2. Mascot (`Lumi`) & Voice/Tone

### `Lumi` (`App/Mascot/Lumi.swift`, `App/Services/Weather.swift`)
- Rendered via normalized sprite-sheet cropping (`Illustration(asset:panel:)`) from `Assets.xcassets`:
  - `LumiMark` — Rounded-square app/login emblem (`cornerRadius: 19`).
  - `LumiWeather` (2×2 sheet) — Context-aware outfits driven by optional Open-Meteo weather:
    - `0` `.sweater` — Default (7 °C – 20 °C, dry).
    - `1` `.shirt` — Warm (≥ 21 °C, dry).
    - `2` `.umbrella` — Rain / drizzle / thunderstorm.
    - `3` `.scarf` — Snow or cold (≤ 6 °C).
  - `IdiomScenes`, `IdiomsA1`…`IdiomsC2`, `LumiIdioms1`…`LumiIdioms7` — Multi-panel idiom illustrations.
- **Moods (`Mood`):**
  - `.happy` — Neutral upright pose (no badge).
  - `.playful` — Upright + `sparkles` badge.
  - `.curious` — `-8°` tilt + `questionmark.bubble.fill` badge.
  - `.sleepy` — `+7°` tilt + `zzz` badge (used for offline/quiet notices and non-fatal errors).

### Companion Tone (`CompanionTone` in `App/Services/LumiAssistant.swift`)
User-selectable in `Profil → Lumi`:
- **Sakin (`gentle`):** Zero pressure, patient encouragement.
- **Samimi (`friendly`, default):** Warm, peer-like encouragement.
- **Hedef odaklı (`focused`):** Concise feedback with one concrete next action.

## 3. Color System

### Brand & Accent Palette
- **Primary Brand Accent:** `Color.indigo` — Primary buttons, section headers, active icons, selected borders, progress bars, and Lumi badges.
- **Dashboard Hero Card Gradient (`App/DeutschMaster.swift`):**
  - Start (`.topLeading`): `RGB(0.10, 0.13, 0.36)` (`#1A215C`)
  - End (`.bottomTrailing`): `RGB(0.24, 0.18, 0.66)` (`#3D2EA8`)
  - Foreground text: `.white`; progress bar tint: `.mint`; primary CTA pill: `.white` fill with `Color.indigo` label.
- **Completion & Mastery Accent:** `Color.teal` / `Color.green` — Used for `Öğrendim` archive actions, completed section progress (`100%`), and mission stamps (`checkmark.seal.fill`).
- **Destructive / Recording / Time Warning:** `Color.red` (stop recording, `< 120s` exam countdown, validation errors) and `Color.orange` (plural `PL` badge, over-target speaking timer, file warnings).

### Semantic Grammatical Gender Colors (`CardDetail`, `TagesKarte`)
Always keep noun article colors consistent across cards and widgets:
- **`der` (Masculine):** `Color.blue`
- **`die` (Feminine):** `Color.pink`
- **`das` (Neuter):** `Color.green`
- **Other POS (Verbs / Phrases):** `Color.indigo`

### Inline Correction Diff Colors (`Companion.swift`)
- **Removed text (strikethrough):**
  - Light: `RGB(0.68, 0.09, 0.13)` · Dark: `RGB(1.00, 0.57, 0.55)`
- **Inserted text (bold + underline):**
  - Light: `RGB(0.00, 0.39, 0.27)` · Dark: `Color.mint`

### User-Selectable Page Backgrounds (`StudyTheme` in `App/Views/Appearance.swift`)
Cards and panels always sit on `Color(uiColor: .secondarySystemGroupedBackground)` while the page canvas adapts to Light / Dark mode:

| Theme | Light RGB | Dark RGB |
| :--- | :--- | :--- |
| **Sistem (`system`)** | `.systemGroupedBackground` | `.systemGroupedBackground` |
| **Deniz (`ocean`)** | `(0.87, 0.94, 1.00)` | `(0.03, 0.11, 0.18)` |
| **Adaçayı (`sage`)** | `(0.87, 0.96, 0.91)` | `(0.04, 0.14, 0.12)` |
| **Lavanta (`lavender`)** | `(0.93, 0.90, 1.00)` | `(0.13, 0.09, 0.19)` |
| **Kum (`sand`)** | `(1.00, 0.94, 0.84)` | `(0.17, 0.12, 0.08)` |

## 4. Typography & Iconography

- **Typeface:** Apple System Font (`SF Pro`) dynamically scaled for Dynamic Type.
  - Use `.design(.rounded)` selectively for friendly callouts: `Morning` Lumi greeting header and `Booklet` question badges (`a`–`h`, numbers).
  - Always attach `.monospacedDigit()` to timers, countdowns, durations (`mm:ss`), scores, and `X / Y` progress counters so layout never jitters while ticking.
- **Exam Booklet Reader (`Booklet.swift`):**
  - Supports `Otomatik` (auto-fitted `16–20pt` based on column width and longest German compound word, scaled by `@ScaledMetric(relativeTo: .body)`) plus explicit `16, 17, 19, 22, 26, 30` pt presets.
  - Hyphenation is disabled (`hyphenationFactor = 0`, `.byWordWrapping`) so German words remain intact for tap-to-lookup.
- **Icons:** SF Symbols exclusively (`sun.max.fill`, `square.stack.3d.up`, `text.magnifyingglass`, `person.crop.circle`, `book.fill`, `headphones`, `pencil.line`, `bubble.left.and.bubble.right.fill`), using `.hierarchical` or solid rendering paired with `Color.indigo`.
