# Technology Stack & Configuration (`docs/TECH_STACK.md`)

## 1. Platform & Build Targets

- **Language & UI:** Swift 5.9 (`SWIFT_VERSION = 5.0` in Xcode build settings), SwiftUI + targeted UIKit/AppKit-free bridges.
- **Deployment Targets:**
  - **iOS App (`DeutschMaster` → MitKarte):** iOS **17.0+** (`TARGETED_DEVICE_FAMILY = 1`, iPhone).
  - **Widget Extension (`TagesKarte`):** iOS **17.0+** (WidgetKit + interactive `AppIntents`).
  - **SwiftPM Core (`StudyCore` / `StudyTests` in `Package.swift`):** iOS 17+ and macOS 12+ (runs `swift test` natively on macOS without simulator boot).
  - **On-Device Generative AI (`LumiAssistant`):** Conditional `#if canImport(FoundationModels)` + `if #available(iOS 26, macOS 26, *)` requiring Xcode 26+ SDK and Apple Intelligence-capable hardware; gracefully degrades to deterministic local rules/templates on older OS/devices.

## 2. Frameworks & External Dependencies

### Apple System Frameworks
- `SwiftUI`, `Combine` — Declarative UI, state reactivity, timers.
- `AVFoundation` — `AVSpeechSynthesizer` (German/TR/EN TTS), `AVAudioRecorder` (16 kHz mono PCM `.caf`), `AVAudioPlayer`, `AVAudioFile`.
- `Speech` — `SFSpeechRecognizer` (`de-DE` on-device & per-clip user-approved server fallback).
- `FoundationModels` — On-device `SystemLanguageModel` / `LanguageModelSession` for Lumi tutoring, news summaries, lexicography, writing feedback, and speaking coaching.
- `Vision` & `VisionKit` — `VNDocumentCameraViewController`, `VNRecognizeTextRequest`, `VNDetectFaceRectanglesRequest`, `VNDetectHumanRectanglesRequest`.
- `PDFKit` — Exam booklet rendering (`PDFView`) and coordinate-aware vocabulary table extraction (`WordListFiles`).
- `WebKit` — Non-persistent `WKWebView` for publisher news articles (`NewsReader`).
- `WidgetKit`, `AppIntents`, `CoreSpotlight` — Lock/Home Screen `Tages-Karte` widget, `Almanca artikel bul` Siri/Shortcuts intent, and Spotlight indexing for built-in nouns.
- `Security` & `CryptoKit` — Keychain storage (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`), PKCE `S256` challenges, SHA-256 PDF/audio fingerprinting, and SHA-1 Whisper model verification.

### Third-Party Binary / Runtime Dependencies
- **`whisper.cpp` `v1.8.7` (`SpeechRuntime/Package.swift`):**
  - Consumed as a pinned XCFramework `.binaryTarget` from `https://github.com/ggml-org/whisper.cpp/releases/download/v1.8.7/whisper-v1.8.7-xcframework.zip` (SHA-256 checksum `501076a091bf4b2d76ec92df9dd13278382dfb266b82bbd438c210a210b84c`).
  - Licenses documented in `App/Whisper-Licenses.txt`.
- **Whisper Base Multilingual Model (`ggml-base.bin`):**
  - Downloaded on demand by the user (~142 MiB) from `https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin`.
  - Verified against SHA-1 `465707469ff3a37a2b9b8d8f89f2f99de7299dac` and stored in `Application Support/Whisper/ggml-base.bin` (`isExcludedFromBackup = true`).

## 3. Backend & External Network Services

| Service | Purpose | Auth / Privacy Posture |
| :--- | :--- | :--- |
| **Supabase (`*.supabase.co`)** | Optional Auth (`/auth/v1/*`), Postgres REST (`/rest/v1/*`), and RPCs (`save_progress`, `delete_my_account`) | Publishable key (`apikey`) + short-lived JWT Bearer token rotated via Keychain refresh token (`SessionLease`). Strict RLS on `profiles`, `friends`, `inbox`, `study_progress`. |
| **Open-Meteo** | Optional city search (`geocoding-api.open-meteo.com`) & current weather (`api.open-meteo.com`) for Lumi outfits | No API key, no GPS/Location permission; sends only user-typed city query or city-center lat/lon. *(Check commercial ToS/attribution before paid/commercial release.)* |
| **Google News RSS** | Regional German headlines (`news.google.com/rss/...`) | Ephemeral `URLSession` (`httpCookieStorage = nil`), strict host check (`news.google.com`), 3 MB cap, blocks `<!DOCTYPE` / `<!ENTITY`. |
| **Publisher Vocab PDFs** | On-demand download of 10 word-list PDFs (`telc.net`, `vhs-lernportal.de`, `goethe.de`) | Downloaded once to `Application Support/WordLists` and parsed locally; manual Files `.pdf` import fallback supported. |

## 4. Local Persistence Layout

- **`UserDefaults.standard`:**
  - App preferences: `translation` (`TR`/`EN`/`DE`), `languageChosen`, `learningGoal`, `introFinished`, `resumeGuest`, `background` (`StudyTheme`), `tone`, `germanVoice`, `voiceSpeed`, `speakingTopicHints`, `booklet.fontSize`, `weather.city`, `weather.place`.
  - Per-owner study data: `"{owner}"` (active `Track`), `"{owner}/{level}:{exam}"` (`ProgressBook` JSON), `"{owner}/exam/{sha256}"` (`MockAttempt` JSON), `"{owner}/paper/{sha256}"` (free-practice notes), `"{owner}/syncLedger"` (`SyncLedger` JSON), `"{owner}/cloud"`, `"{owner}/imported"`.
- **iOS Keychain (`AccountVault`):**
  - Scoped to service `"{bundleIdentifier}.{CloudHost}"` with accounts `"login"` (`SavedLogin`: user profile + refresh token) and `"email"` (`EmailLink`: PKCE verifier). Device-only (`WhenUnlockedThisDeviceOnly`).
- **Filesystem:**
  - `Documents/PracticePapers/{pdf_sha256}/` — User-imported `paper.pdf`, `title.txt`, `audio.mp3`, `audio02.mp3`…`audio12.mp3`.
  - `Application Support/WordLists/` — Downloaded/imported publisher PDFs + parsed `*.pdf.json` `[WordEntry]` caches.
  - `Application Support/Whisper/ggml-base.bin` — Offline Whisper model.
  - `FileManager.default.temporaryDirectory/speaking-{uuid}.caf` — Ephemeral microphone clips (wiped after turn/cancel/background).

## 5. Build Configuration & Environment Variables

### Xcode Build Settings (`Config.xcconfig` & gitignored `Local.xcconfig`)
`Config.xcconfig` defines safe empty/example defaults and includes `#include? "Local.xcconfig"`. Values are injected into `Info.plist` (`CloudHost`, `PublicKey`) and bundle identifiers:

| Variable | Default (`Config.xcconfig`) | Description & Constraints |
| :--- | :--- | :--- |
| `PRODUCT_BUNDLE_IDENTIFIER` | `com.example.deutschmaster` | Main iOS app Bundle ID. Changing it changes local sandbox/Keychain scope. |
| `WIDGET_BUNDLE_IDENTIFIER` | `com.example.deutschmaster.TagesKarte` | Must be prefixed with `$(PRODUCT_BUNDLE_IDENTIFIER).`. |
| `DEVELOPMENT_TEAM` | *(unset)* | Apple Developer Team ID (set in `Local.xcconfig` for device builds). |
| `CLOUD_HOST` | *(empty)* | Bare Supabase hostname **without** protocol or path, must end in `.supabase.co` (e.g., `xyz.supabase.co`). When empty, app runs cleanly in offline mode. |
| `SUPABASE_PUBLIC_KEY` | *(empty)* | Supabase **publishable / anon** key (`sb_publishable_...`). **Never** put `service_role` or SMTP secrets here. |

### Test & Tooling Environment Variables
- `MITKARTE_PDFS` — Optional directory path containing the 10 original publisher vocabulary PDFs when running `swift test --filter WordListTests.testPublisherFiles`.
