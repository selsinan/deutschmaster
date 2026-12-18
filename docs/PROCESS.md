# Engineering & Release Process (`docs/PROCESS.md`)

## 1. Branching & Working Tree Hygiene

- **Branches:**
  - `main` — Stable baseline branch.
  - `codex/ios-test` — Active `0.2.0` iOS testing and feature integration branch.
- **Git Hygiene Rules:**
  - Never commit `Local.xcconfig`, `xcuserdata/`, `DerivedData/`, `.build/`, or copyrighted exam PDFs/MP3s.
  - Xcode `16+` uses `PBXFileSystemSynchronizedRootGroup` for `App/` and `DailyWidget/` (new Swift files inside `App/` automatically join the app target), **except** `DailyWidget` explicitly compiles shared model files (`App/Models/Study.swift`, `App/Models/Content.swift`, `App/Models/Review.swift`). If you split types out of those three files and `DailyWidget` needs them, update `DeutschMaster.xcodeproj/project.pbxproj`.
  - Keep `Package.swift` (`StudyCore` exclusions/sources) aligned whenever adding directories under `App/`.
  - Before pulling on test machines with local signing edits: inspect `git diff -- DeutschMaster.xcodeproj/project.pbxproj`, prefer `Local.xcconfig` over editing `project.pbxproj`, and use `git pull --ff-only`.

### Parallel development for MitKarte

Use separate checkouts or cloud sessions. Select the assigned branch explicitly in each session. Both branches start from the same project revision. Each session needs its own authorized repository connection.

| Branch | Default scope |
| --- | --- |
| `codex/ios-app` | SwiftUI, services, sync, backend, Xcode project and related tests |
| `codex/learning-content` | Original lessons, vocabulary, grammar, exam exercises and content tests |

1. Check the current branch and working tree. Fetch the latest remote refs. Inspect open PRs targeting `codex/ios-test` for overlapping files. If a local branch has diverged, inspect both sides before reconciling and preserve local changes.
2. Keep one task per PR. Agree on a single editor for shared models, the string catalog, project settings and shared status files when both tasks touch them. Put independent content and tests in separate files where feasible.
3. Target **`codex/ios-test`** explicitly when opening a PR. Record the goal, files touched, tests run or blocked and next step in the PR body. Keep private notes, credentials and licensed source materials out of public descriptions and commits.
4. After the first PR lands, merge the updated integration branch into the other work branch and repeat the affected checks before merging. Use a merge commit for reusable branches to preserve ancestry. If a branch was deleted after merge, recreate it from the updated integration branch.
5. For a new session, read the assigned branch's open PR or latest commit plus only the relevant document listed in AGENTS.md. Use STATUS for shipped behavior and PLAN for backlog changes.

## 2. Verification & Quality Gates (Local & CI)

Run the non-destructive verification script before every merge or handoff:

```bash
bash Scripts/check_ios.sh
```

What `Scripts/check_ios.sh` executes:
1. **Swift Core Unit Tests:** `swift test` (runs all 13 XCTest suites in `Tests/` against `StudyCore` on macOS).
   - *Sandboxed/CI tip:* If user-level caches are read-only, pass `--scratch-path /tmp/dm-build --cache-path /tmp/dm-cache`.
2. **Python Tooling Tests:** `python3 -m unittest discover -s Scripts -q` (verifies `Scripts/import_telc.py` simulator resolution and bundle installation logic).
3. **Unsigned iOS Simulator Build:**
   ```bash
   xcodebuild -project DeutschMaster.xcodeproj -scheme DeutschMaster \
     -configuration Debug -destination 'generic/platform=iOS Simulator' \
     CODE_SIGNING_ALLOWED=NO build
   ```
   *(Validates SwiftUI views, ViewModels, `SpeechRuntime` `whisper.cpp` XCFramework linking, `DailyWidget` extension, and `.xcstrings` catalogs without touching running simulators or signing certificates.)*

### Manual Device / Simulator Pre-Release Checks
- Verify UI across `TR`, `EN`, and `DE` languages, all 5 themes (`system`, `ocean`, `sage`, `lavender`, `sand`) in Light & Dark mode, small screens, large Dynamic Type, VoiceOver, and Reduce Motion.
- Test microphone permission denial, airplane mode with Whisper installed, and background interruption during `Sprechen` recording.

## 3. Database Migrations & SQL Testing (Supabase)

SQL files live in `Backend/` and are applied manually via the Supabase SQL Editor (or `psql` in disposable local Postgres):

| File | Role | Safe on Production? |
| :--- | :--- | :--- |
| `Backend/setup.sql` | Initial bootstrap: `profiles`, `register_nick()` auth trigger, `friends`, `inbox`, RLS policies, `delete_my_account()` RPC. | **Once only** on a brand-new project. |
| `Backend/progress.sql` | Idempotent migration (`create table if not exists`, `drop policy if exists`, `create or replace function`): adds `study_progress` table and `save_progress` optimistic-concurrency RPC. | **Yes** (transactional `begin; ... commit;`). |
| `Backend/confirm-signup.html` | Tricolor/trilingual OTP email template (`{{ .Token }}`) pasted into *Supabase → Authentication → Emails → Confirm sign up*. | Yes (Dashboard config). |
| `Backend/check.sql` | Creates mock `auth` schema, roles (`anon`, `authenticated`), and JWT helper for local testing. | **NEVER run on live Supabase.** |
| `Backend/policies.test.sql` | Verifies RLS isolation on `profiles`, `friends`, `inbox`, and account deletion. | **NEVER run on live Supabase.** |
| `Backend/progress.test.sql` | Verifies `study_progress` RLS, revision conflict rejection, and 4 MiB payload bounds. | **NEVER run on live Supabase.** |

### Running SQL Tests Locally
Use two **empty, disposable local PostgreSQL databases** (one connection each):
1. Social & Auth RLS suite: run `Backend/check.sql` → `Backend/setup.sql` → `Backend/policies.test.sql`.
2. Cloud Sync RPC suite: run `Backend/check.sql` → `Backend/setup.sql` → `Backend/progress.sql` → `Backend/progress.test.sql`.

### Migration & Rollback Rules
- Write all new migrations idempotently inside `BEGIN; ... COMMIT;` blocks like `Backend/progress.sql`.
- **Backward Compatibility:** Shipped iOS clients cannot be force-upgraded instantly. Never drop or rename RPC arguments (`save_progress(expected, next_id, contents)`, `delete_my_account()`) or break `StudyArchive` JSON `format = 1` without supporting older clients.
- **Rollback:**
  - *Cloud Sync rollback:* Disable or revert `save_progress` RPC; clients keep all study data locally and surface `"Eşitleme bekliyor"` without data loss.
  - *iOS App rollback:* Promote previous TestFlight build or submit expedited App Store build with incremented `CURRENT_PROJECT_VERSION` (build number); preserve `PRODUCT_BUNDLE_IDENTIFIER` and storage keys so on-device data stays intact.

## 4. Deployment (TestFlight & App Store)

1. Ensure `Local.xcconfig` has production `PRODUCT_BUNDLE_IDENTIFIER`, `WIDGET_BUNDLE_IDENTIFIER`, `DEVELOPMENT_TEAM`, `CLOUD_HOST`, and `SUPABASE_PUBLIC_KEY` (publishable key only).
2. Increment `CURRENT_PROJECT_VERSION` (and `MARKETING_VERSION` when cutting a new release) in `DeutschMaster.xcodeproj`.
3. In Xcode: select **Any iOS Device (arm64)** → **Product → Archive** → **Organizer → Validate App** → **Distribute App → App Store Connect → Upload**.
4. Configure custom SMTP and rate limits in Supabase before external beta/production traffic (Supabase's default mailer only delivers to project team members).
5. Ensure Redirect URL `mitkarte://auth/callback` is registered in *Supabase → Authentication → URL Configuration*.

## 5. Production Access & Security Boundaries

- **Zero Secrets in Repo/Client:** `service_role` keys, Postgres connection strings, and SMTP passwords live **exclusively** in the Supabase Dashboard / operator password manager—never in `Local.xcconfig`, CI logs, or agent prompts.
- **User Data Privacy:** `study_progress.payload` stores Base64-encoded user progress up to 4 MiB; operators must avoid inspecting personal user payloads in production and rely on local synthetic fixtures (`Tests/`, `Backend/*.test.sql`) to reproduce sync bugs.
