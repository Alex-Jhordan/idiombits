# TASKLOG - IdiomBits

**Project:** IdiomBits — Personal Idiomatic English Acquisition App (Android + Stateless AI Proxy)  
**Created Date:** 2026-11-29  
**Stack:** Python 3.11+ (FastAPI) | Flutter (Dart) | Drift (SQLite) | Riverpod | `flutter_local_notifications`

---

## Phase 1: Repository Initialization & Stateless FastAPI Backend

- [X] ### Task 1.1: Monorepo / Workspace Directory Structure Setup
  - Work from the existing workspace root `idiombits-workspace/`; do not create a nested workspace or move `.github/docs/`.
  - Create `idiombits-api/` (FastAPI backend) and `idiombits_mobile/` (Flutter Android app) if they do not already exist. Keep the existing documentation files in `.github/docs/`.
  - Verify Python 3.11+ is installed with `py -3.11 --version`; install it if needed before creating the API environment.
  - Initialize Git at this workspace root only if it is not already a repository. Configure the root `.gitignore` to ignore `.venv/`, `__pycache__/`, `.pytest_cache/`, `.env` and `**/.env`, Flutter build artifacts (`build/`, `.dart_tool/`), Android `local.properties`, and signing files (`*.jks`, `*.keystore`, `key.properties`).

- [X] ### Task 1.2: FastAPI Project Scaffolding and Dependencies
  - From the workspace root, enter `idiombits-api/` with `cd idiombits-api` and create the virtual environment with `python -m venv .venv`.
  - Create `requirements.txt` in `idiombits-api/` (for example, in the editor) and add one runtime dependency per line: `fastapi`, `uvicorn[standard]`, `pydantic-settings`, `python-dotenv`, Google's Gemini SDK (`google-genai`), and `httpx` for handling provider transport errors.
  - Create `requirements-dev.txt` in `idiombits-api/` and add `-r requirements.txt`, `pytest`, and `httpx`, each on its own line. The `-r` line tells pip to include the runtime dependencies from `requirements.txt`.
  - From `idiombits-api/`, install the dependencies with `.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt`. This reads both requirements files and installs their packages into `.venv`; it does not create or populate either file. Activating `.venv` first is optional when using this command.
  - Create the directory structure:
    ```text
    idiombits-api/
    ├── app/
    │   ├── __init__.py
    │   ├── main.py
    │   ├── config.py
    │   ├── schemas.py
    │   └── services/
    │       ├── __init__.py
    │       └── idiomizer.py
    ├── tests/
    │   └── test_idiomize.py
    ├── .env.example
    ├── requirements.txt
    └── requirements-dev.txt
    ```
  - Configure `app/config.py` using Pydantic Settings and `SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")` to load `LLM_API_KEY` and `LLM_MODEL_NAME` (default `gemini-3-flash-preview`) from environment variables or the local `.env`. Keep the upstream timeout fixed at 8 seconds.
  - Create `.env.example` with safe placeholders only:
    ```dotenv
    LLM_API_KEY=replace_with_local_key
    LLM_MODEL_NAME=gemini-3-flash-preview
    ```
  - From `idiombits-api/`, run `if not exist .env copy .env.example .env`, then run `notepad .env` and add the real key locally. Never put the key in Flutter, the APK, source control, or command examples.

- [X] ### Task 1.3: Implement `POST /api/v1/idiomize` Endpoint and Prompt Engine
  - In `app/schemas.py`, define Pydantic models:
    - `IdiomizeRequest` with `spanish_phrase: str = Field(..., min_length=1, max_length=200)` and a strip validator rejecting whitespace-only strings.
    - `IdiomizeResponse` with `english_phrase: str`.
  - In `app/services/idiomizer.py`, implement `async def translate_to_idiomatic_english(spanish_phrase: str) -> str` using `gemini-3-flash-preview` and this system prompt:
    ```text
    You are an expert bilingual translator specializing in natural, everyday spoken English.
    Translate the user's Spanish phrase into the single most natural, idiomatic English expression used in daily conversation.
    Avoid literal, word-for-word robotic translations. Use a standard, natural, conversational tone, neither overly formal nor obscure slang.
    Preserve the original intent, tense, and emotional nuance.
    Return only valid JSON with one key, "english_phrase". Do not include explanations, alternatives, phonetic guides, or extra commentary.
    ```
    Configure structured JSON output and reject malformed responses or blank `english_phrase` values.
  - In `app/main.py`, register `POST /api/v1/idiomize` and `GET /health`. Keep the API stateless: do not store or log phrase text, translations, or keys. Return `504` for provider timeouts, `502` for provider errors or malformed/empty output, and do not return a fabricated translation.
  - Enforce the fixed 8-second Gemini timeout with `asyncio.wait_for` or the SDK's equivalent request timeout. Catch only expected timeout/provider/parse errors at the API boundary and map them to the stated HTTP responses.
  - Keep this API as a local proxy for the Android app; do not add authentication, user accounts, a database, phrase persistence, CORS configuration, or public deployment.
  - Write unit tests in `tests/test_idiomize.py` using `fastapi.testclient.TestClient` and a mocked Gemini service. Verify valid translation (`200`), missing/invalid/whitespace-only/oversized input (`422`), timeout (`504`), invalid provider output or provider errors (`502`), and `/health` (`200`) without secrets. Tests must not call Gemini.
  - From `idiombits-api/`, run `.\.venv\Scripts\python.exe -m pytest -q`. Start local development with `.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000`; confirm `/health` responds before testing phrase translation.

---

## Phase 2: Flutter App Initialization & Clean Layered Architecture

- [ ] ### Task 2.1: Flutter Project Creation and Package Configuration
  - Before creating the app, verify `flutter --version`, `dart --version`, `flutter doctor -v`, and `adb --version`. Install Flutter stable, Android Studio/SDK, and Android platform tools if missing; install Android SDK Platform 35 and API 26, then confirm an API 35 emulator is visible with `adb devices`.
  - From the existing workspace root, run `flutter create --org com.idiombits --platforms android idiombits_mobile`.
  - Confirm the generated entry point is `idiombits_mobile/lib/main.dart`; keep and extend it rather than creating a second entry point.
  - Update `idiombits_mobile/pubspec.yaml` with runtime dependencies:
    - State management: `flutter_riverpod`
    - Local database: `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`
    - Notifications & scheduling: `flutter_local_notifications`, `timezone`, `flutter_timezone`
    - Networking: `dio`
    - Functional utilities: `intl`
  - Add dev dependencies in `pubspec.yaml`: `drift_dev`, `build_runner`, and `flutter_test`.
  - Run `flutter pub get` from `idiombits_mobile/` to verify dependency resolution.

- [ ] ### Task 2.2: Feature-First Folder Structure and Environment Config
  - Keep the client Android-only. Do not add login, accounts, extra test types, other languages, audio/TTS, widgets, or remote phrase storage.
  - Inside `idiombits_mobile/lib/`, create the modular directory hierarchy:
    ```text
    lib/
    ├── core/
    │   ├── config/
    │   │   └── app_env.dart
    │   ├── database/
    │   │   ├── app_database.dart
    │   │   └── app_database.g.dart
    │   ├── services/
    │   │   └── notification_scheduler_service.dart
    │   └── utils/
    │       ├── cycle_time_helper.dart
    │       └── text_normalizer.dart
    ├── features/
    │   ├── onboarding/
    │   │   └── presentation/
    │   │       └── permission_setup_screen.dart
    │   ├── phrases/
    │   │   ├── data/
    │   │   │   ├── phrase_remote_datasource.dart
    │   │   │   └── phrase_repository.dart
    │   │   ├── domain/
    │   │   │   └── phrase_status.dart
    │   │   └── presentation/
    │   │       ├── providers/
    │   │       │   └── phrases_provider.dart
    │   │       ├── screens/
    │   │       │   └── home_screen.dart
    │   │       └── widgets/
    │   │           ├── add_phrase_sheet.dart
    │   │           ├── nightly_test_banner.dart
    │   │           └── phrase_card.dart
    │   └── recall_test/
    │       └── presentation/
    │           ├── providers/
    │           │   └── recall_test_provider.dart
    │           └── screens/
    │               └── active_recall_screen.dart
    └── main.dart
    ```
  - Configure `lib/core/config/app_env.dart` reading `API_BASE_URL` via `String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api/v1')`.

---

## Phase 3: Drift (SQLite) Persistence & Core Domain Logic

- [ ] ### Task 3.1: Define Drift Tables and Generate Database Code
  - In `lib/features/phrases/domain/phrase_status.dart`, define `enum PhraseStatus { registered, active, learned }`.
  - In `lib/core/database/app_database.dart`, define two Drift tables:
    - `Phrases`: `id` (`autoIncrement`), `spanishText` (`text`), `englishText` (`text`), `status` (`textEnum<PhraseStatus>()`), `createdAt` (`dateTime`), nullable `activatedAt` and `learnedAt`, and nullable `lastNotificationScheduledDate` (`text`, device-local `YYYY-MM-DD`). This notification marker prevents rescheduling the same phrase on the same day; it is not a notification history.
    - `TestState`: singleton row (`id = 1`) with nullable `testStartedDate` (`text`), initially null and overwritten whenever a test starts on a later local calendar date. Ensure the singleton row exists on first database open. Do not accumulate test history.
  - Persist only phrase data/status, the notification-scheduled date per phrase, and the single test-start date marker. Never persist test snapshots, answers, scores, or test history.
  - Store the database in the app support directory using `NativeDatabase.createInBackground`; provide an in-memory database connection for tests and run `dart run build_runner build --delete-conflicting-outputs` from `idiombits_mobile/` to generate `app_database.g.dart`.

- [ ] ### Task 3.2: Implement Time Window, Cycle Date, and Text Normalization Helpers
  - In `lib/core/utils/cycle_time_helper.dart`, implement:
    - `enum AppOperationalPhase { quietPeriod, passiveExposure, testWindow }`
    - `AppOperationalPhase getCurrentPhase(DateTime now)`: returns `quietPeriod` from `00:00` to `08:59`, `passiveExposure` from `09:00` to `17:59`, and `testWindow` from `18:00` to `23:59`, in device-local time.
    - `String getCurrentCycleDate(DateTime now)`: returns the device-local `YYYY-MM-DD` date for `now`.
  - In `lib/core/utils/text_normalizer.dart`, implement `String normalizeEnglishText(String input)` and `bool isAnswerCorrect(String userInput, String expectedEnglish)` (lowercase, remove punctuation including apostrophes, collapse repeated whitespace, trim, and compare exactly; do not expand contractions or accept synonyms).

- [ ] ### Task 3.3: Implement Phrase Repository & FIFO Queue Rebalancing
  - In `lib/features/phrases/data/phrase_remote_datasource.dart`, implement `Future<String> fetchIdiomaticEnglish(String spanishPhrase)` using `Dio` with a 10-second timeout calling `POST /idiomize`.
  - In `lib/features/phrases/data/phrase_repository.dart`, implement transactional methods on `AppDatabase`:
    - `Future<void> rebalanceActivePool()`: counts rows where `status == active`; if `< 5`, queries oldest `registered` rows ordered by `createdAt ASC` up to `5 - activeCount` and updates them to `active` with `activatedAt = DateTime.now()`.
    - Break ties in FIFO order by `id ASC` after `createdAt ASC`.
    - `Future<void> addPhrase(String spanish, String english)`, `markPhraseAsLearned(int phraseId)`, and `deletePhrase(int phraseId)`: perform each state mutation and any required FIFO promotion in one Drift transaction.
    - A successful test answer changes only that phrase to `learned` immediately and promotes the oldest registered phrase into the active pool if space is available. Do not add a promoted phrase to an already-created test snapshot.
    - Reactive streams: `Stream<List<Phrase>> watchPhrasesByStatus(PhraseStatus status)` and a provider reading the singleton `testStartedDate` marker.
    - Provide an operation that writes today's local date to `testStartedDate` only when a test session starts. The marker blocks another session on that date and is overwritten on a later eligible date; never add per-answer or per-session records.

---

## Phase 4: Android Permissions & Daytime Passive Notification Scheduler

- [ ] ### Task 4.1: Configure AndroidManifest Permissions and Notification Channels
  - In `idiombits_mobile/android/app/src/main/AndroidManifest.xml`, add permissions:
    - `android.permission.INTERNET`
    - `android.permission.POST_NOTIFICATIONS`
    - `android.permission.SCHEDULE_EXACT_ALARM`
    - `android.permission.RECEIVE_BOOT_COMPLETED`
  - Check the installed `flutter_local_notifications` version's setup instructions and register its required notification and boot receivers with the required manifest attributes; do not guess receiver names.
  - Permit cleartext HTTP only in `android/app/src/debug/AndroidManifest.xml` for local development. Do not weaken release manifest network security.
  - Request notification permission on Android 13+ and exact-alarm permission through the plugin; handle denied permission without preventing phrase saving or offline use.

- [ ] ### Task 4.2: Implement Passive Notification Distribution Service
  - In `lib/core/services/notification_scheduler_service.dart`, initialize `FlutterLocalNotificationsPlugin` and the `timezone` database, and use the device's current local timezone.
  - Create a silent Android notification channel (`id: 'passive_phrase_exposure'`, `importance: Importance.low`, `playSound: false`, `enableVibration: false`).
  - Implement `Future<void> syncDaytimeNotifications(List<Phrase> activePhrases, DateTime now)`:
    - Work in device-local time. If there are no active phrases or it is 18:00 or later, do not schedule.
    - Calculate `start = max(now + 5 minutes, today at 09:00)` and `end = today at 17:55`; if `start > end`, do not schedule.
    - Distribute up to five active phrases as evenly as possible across `[start, end]`. Schedule no more than one notification per active phrase per local calendar day.
    - Skip a phrase when its `lastNotificationScheduledDate` equals today's local date. Use a deterministic notification ID based on phrase ID and `zonedSchedule` with `AndroidScheduleMode.exactAllowWhileIdle`, English `title`, and Spanish `body`.
    - Keep valid pending notifications for phrases that remain active. Cancel only obsolete pending notifications belonging to this app; do not cancel and recreate an already-delivered notification or cancel notifications from other apps.
    - After each schedule succeeds, persist today's date in that phrase's `lastNotificationScheduledDate`. If scheduling fails, do not write the marker; surface the failure instead of silently reporting success.
    - Tapping a notification opens the app home screen. Do not put test state or answer data in its payload.
  - Wire `PhraseRepository` mutations and app startup/resume to sync the current active set. Re-sync after timezone changes so the schedule follows device-local time.

---

## Phase 5: UI Implementation (Onboarding, Home, Add Sheet & Nightly Test)

- [ ] ### Task 5.1: First-Launch Permission Setup Screen
  - In `lib/features/onboarding/presentation/permission_setup_screen.dart`, build a single-screen onboarding view explaining the `09:00` – `18:00` lock-screen passive exposure window.
  - Wire `"Enable Permissions"` to call `requestNotificationsPermission()` and `requestExactAlarmsPermission()` on the Android plugin implementation, then navigate to `HomeScreen`.

- [ ] ### Task 5.2: Home Screen, Status Tabs, and Nightly Test Banner
  - In `lib/features/phrases/presentation/providers/phrases_provider.dart`, expose Riverpod `StreamProvider`s for `activePhrases`, `registeredPhrases`, and `learnedPhrases`, plus `testEligibilityProvider`. Enable starting only from `18:00` through `23:59`, when active phrases exist and `testStartedDate` is not today's local date.
  - In `lib/features/phrases/presentation/widgets/nightly_test_banner.dart`, render the top status card with these states: `09:00–17:59`: `"Passive mode active. Test unlocks at 6:00 PM."`; eligible test: `"Ready for your daily recall (X phrases)."`; already attempted: `"Today's test has been used. Come back tomorrow at 6:00 PM."`; no active phrases: `"Add phrases to start learning."`; `00:00–08:59`: `"Notifications start at 9:00 AM. Your test opens at 6:00 PM."`. Disable the button except when eligible.
  - In `lib/features/phrases/presentation/widgets/phrase_card.dart` and `home_screen.dart`, build the 3-tab layout (`Active (X/5)`, `Queue (X)`, `Learned (X)`), phrase cards showing bold English and muted Spanish text, swipe/icon deletion with confirmation, and the `+ Add Phrase` FAB.

- [ ] ### Task 5.3: Add Phrase Bottom Sheet Modal
  - In `lib/features/phrases/presentation/widgets/add_phrase_sheet.dart`, build a modal bottom sheet with a multi-line Spanish input field (`maxLength: 200`) and `"Translate & Save"` CTA.
  - Handle loading state (`"Adapting..."` spinner, disabled input), `DioException` offline/timeout states (inline error banner preserving typed text), and success state (closing modal and showing confirmation snackbar).

- [ ] ### Task 5.4: Single-Attempt Active Recall Test Screen
  - In `lib/features/recall_test/presentation/providers/recall_test_provider.dart`, implement a `StateNotifier` that:
    - When the user starts a test, verify the local time is `18:00–23:59`, the active list is non-empty, and today's marker is unset. Immediately write today's local date to `testStartedDate`, then snapshot the current active phrases (`List<Phrase> testQueue`) in memory. This consumes the only test session for the date, even if the app closes or the user exits.
    - Tracks `currentIndex`, `userInput`, `isChecked`, `lastAnswerCorrect`, and `learnedCount` in memory only. Do not persist the snapshot, answers, score, or test history.
    - On `submitAnswer()`, permit one answer per phrase and compare with `isAnswerCorrect()`. If incorrect, reveal the expected English and leave the phrase active. If correct, immediately call `phraseRepository.markPhraseAsLearned(currentPhrase.id)`; do not add a promoted phrase to the snapshot. Persist only the phrase status transition.
    - If the app closes or the user confirms exit, do not restore or restart the session on the same date; already learned phrases remain learned and unanswered phrases remain active.
    - If a test starts before midnight and the app stays open, allow that in-memory session to finish after midnight; do not extend test eligibility for starting a new session.
  - In `lib/features/recall_test/presentation/screens/active_recall_screen.dart`, build the test UI with `PopScope` confirmation (`"If you exit now, you won't be able to resume or restart today's test. Exit?"`), progress header (`"Phrase X of Y"`), Spanish prompt card, English `TextField` (`autocorrect: false`, `enableSuggestions: false`), `"Check Answer"` / `"Next"` feedback loop, and completion summary. Keep the score in memory only.

---

## Phase 6: Automated Testing & Local Pilot

- [ ] ### Task 6.1: Unit & Widget Test Suite
  - Create `test/domain/fifo_queue_test.dart` using an in-memory Drift database (`NativeDatabase.memory()`) verifying 5-active cap, FIFO ordering by `createdAt`, and immediate promotion upon `markPhraseAsLearned`.
  - Create `test/utils/cycle_time_helper_test.dart` verifying quiet/passive/test phases at `00:00`, `08:59`, `09:00`, `17:59`, `18:00`, and `23:59`, and verifying that `cycle_date` uses the current local date.
  - Create `test/utils/text_normalizer_test.dart` verifying case, punctuation, and whitespace normalization without synonym or contraction expansion.
  - Add tests that today's test marker blocks a second session, is overwritten on a later date, and is not written when no test starts. Verify an interrupted test cannot resume and that no snapshot, answer, score, or test history is persisted.
  - Test notification scheduling does not schedule a phrase twice in one local date, never exceeds five daily notifications, and does not reschedule delivered notifications during app resync.
  - Add focused widget tests for test eligibility, phrase-add loading/error/success, and correct/incorrect answer feedback. Use fake services; tests must not call Gemini or schedule real notifications.
  - Run `dart format lib test`, `flutter analyze`, and `flutter test` from `idiombits_mobile/`; fix failures before continuing.

- [ ] ### Task 6.2: Run Local API & Android Pilot
  - Run the backend tests with `.\.venv\Scripts\python.exe -m pytest -q` from `idiombits-api/`. Start the API with `.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000`; verify `GET /health` and `POST /api/v1/idiomize`. Keep the Gemini key only in the local API `.env`.
  - From `idiombits_mobile/`, run the app on an Android emulator with `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1`. For a physical phone, use the development computer's private Wi-Fi IPv4 address and keep both devices on the same trusted local network. Do not use router port forwarding or public hosting.
  - Verify phrase creation uses the API, phrase data remains in local SQLite, and listing, testing, grading, and notifications still work offline after creation.
  - Manually verify notification permission granted/denied behavior; silent notifications with English title and Spanish body only from `09:00` to `17:55`; at most five active phrases with FIFO promotion; test availability only from `18:00` to `23:59`; one answer per phrase; correct answers persist as learned; wrong answers reveal the translation and remain active; exiting consumes the date; no test snapshot, answer, score, or history is saved; autocorrect/suggestions are disabled.
  - Run a one-week local pilot with three acquaintances. Observe whether daytime exposure helps recall and whether the notification frequency feels excessive. The app must not persist participant scores or answers. Public deployment, APK signing, and public distribution are out of scope.