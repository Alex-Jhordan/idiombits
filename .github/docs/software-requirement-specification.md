# Software Requirement Specification (SRS)

## 1. Functional Requirements

### 1.1 Phrase Management & AI Adaptation
- **RF-01 (Spanish Input Only):** The system must allow users to manually input a phrase or idea via a Spanish text field. Empty or whitespace-only inputs must be rejected. Automatic language detection or translation validation is not performed: Spanish-only behavior is enforced by labeling and field copy, and the UI shows this limitation to the user. Normalization for validation is limited to trimming surrounding whitespace.
- **RF-02 (Idiomatic Translation):** Upon submitting a valid Spanish phrase, the mobile app must send the text to the FastAPI backend and store the returned natural/everyday English translation locally.
- **RF-03 (Single Translation Output):** The system must store and display only one optimal everyday English adaptation per Spanish phrase, with no additional definitions, alternatives, or context notes.
- **RF-04 (Phrase Lifecycle States):** Every stored phrase must belong to one of three mutually exclusive states:
  - `registered`: Queued and waiting for an active slot.
  - `active`: Currently in the daily rotation (maximum of **5** concurrent phrases).
  - `learned`: Successfully answered during a nightly recall test.
- **RF-05 (FIFO Queue Promotion):** Whenever the count of `active` phrases drops below 5 (either on initial creation or after a phrase transitions to `learned`), the system must immediately promote the oldest phrase in `registered` status (by creation timestamp) to `active` until the active pool reaches 5 or the queue is empty.
- **RF-06 (Phrase Listing & Deletion):** Users must be able to view all saved phrases filtered or grouped by status (`Active`, `Registered`, `Learned`) and delete any phrase. Deleting an `active` phrase triggers **RF-05**.

### 1.2 Passive Exposure (Local Notifications)
- **RF-07 (Exposure Window):** The system must schedule local notifications strictly within the fixed daily window from **09:00 to 18:00** (device local time).
- **RF-08 (Notification Content & Behavior):** Each notification must be silent (no sound, no vibration) and display the idiomatic English phrase as the title and the original Spanish phrase as the body. Tapping the notification opens the app home screen.
- **RF-09 (Dynamic Rescheduling):** Only phrases currently in `active` status (maximum 5) are eligible for notifications. Each active phrase receives at most one notification per day. Whenever the set of `active` phrases changes during the exposure window, pending notifications for the remainder of the day must be recalculated and rescheduled.

### 1.3 Nightly Active Recall Test
- **RF-10 (Test Availability Window):** A `"Take Test"` (`"Tomar prueba"`) button must be disabled from midnight until **18:00**, and become enabled from **18:00 until midnight** on the same device-local calendar day, provided there is at least 1 `active` phrase and that day's test has not been started.
- **RF-11 (One Test Session per Day):** The user may start one test session per calendar day, between `18:00` and midnight. Starting the test consumes the attempt immediately. If started before midnight, the session may be completed after midnight while the app process remains open. If the user confirms navigation/Back exit or the app process closes, the session ends and cannot be resumed or restarted that date. Temporary app backgrounding or system interruptions are not treated as an explicit exit while the process remains alive.
- **RF-12 (Test Scope Snapshot):** When the test starts, the system snapshots the current `active` phrases (up to 5) in memory only. Neither the snapshot nor per-phrase answers or test results are persisted. Newly promoted phrases resulting from correct answers during the test must not be appended to the ongoing test session.
- **RF-13 (Active Recall Mechanics):** For each phrase in the test snapshot, the system displays the original Spanish phrase and allows exactly one answer, which must be the corresponding idiomatic English phrase.
- **RF-14 (Answer Validation & Normalization):** The system must validate the user's input against the stored English translation by converting both strings to lowercase, trimming leading/trailing spaces, collapsing repeated spaces, and removing punctuation. Do not accept synonyms or expand contractions.
- **RF-15 (Atomic State Transition):**
  - If the normalized answer matches: the phrase immediately transitions to `learned`, `learned_at` is recorded, and **RF-05** immediately fills the vacant `active` slot if a registered phrase is queued. The promoted phrase is not added to the current test snapshot.
  - If the normalized answer does not match: the system displays the expected English phrase as feedback, and the phrase remains in `active` status.
  - If the user exits the test mid-session or closes the app: completed state transitions remain persisted, unanswered phrases remain `active`, and the daily attempt remains consumed. The test cannot be resumed.

## 2. Non-Functional Requirements

- **RNF-01 (Offline-First Persistence):** Phrase records and state transitions are stored locally on the device using SQLite via Drift. Store only the date of the most recently started test session as a single local marker to prevent a second attempt that day, and one local notification-scheduled date per phrase to prevent same-day rescheduling; do not persist test snapshots, answers, scores, or test history. Internet connectivity is required **only** when creating a new phrase to fetch its idiomatic English translation.
- **RNF-02 (API Latency & Error Handling):** The backend must stop waiting for the Gemini response after 8 seconds; the mobile request must time out after 10 seconds. Show a clear, non-blocking error if the device is offline, either timeout occurs, or the AI provider fails, without losing the user's typed Spanish input.
- **RNF-03 (Stateless Backend & Security):** The FastAPI backend must not persist any user data or phrase history. It acts strictly as a stateless proxy to keep the LLM API key secure and out of the Android `.apk`.
- **RNF-04 (Platform Compatibility):** The mobile application must target Android 8.0 (API level 26) through Android 15 (API level 35).
- **RNF-05 (Battery & Alarm Reliability):** The app must guide the user during first launch to grant notification permissions (`POST_NOTIFICATIONS`) and exact alarm scheduling (`SCHEDULE_EXACT_ALARM`) to prevent Android OEM battery savers from suppressing scheduled daytime notifications. Permission denial must not block phrase creation or the offline test. The app should show a short explanation that notifications may be delayed or unavailable, but it must not repeatedly prompt or block app use. Battery-saver exceptions are optional manual-device actions and are not guaranteed by the app.