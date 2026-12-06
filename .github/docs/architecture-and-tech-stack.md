# Architecture and Tech Stack

## 1. System Architecture
The system follows a **Local-First Mobile + Stateless AI Proxy** architecture. All state and scheduling live on the client device, while a minimal backend isolates third-party LLM credentials.

```text
+-------------------------------------------------------+
|              Android Client (Flutter)                 |
|                                                       |
|  +---------------+    +----------------------------+  |
|  | Presentation  |--->| Application / Domain Logic |  |
|  | (UI / State)  |    | (Queue, Windows, Grading)  |  |
|  +---------------+    +-------------+--------------+  |
|                                     |                 |
|                       +-------------v--------------+  |
|                       |    Infrastructure Layer    |  |
|                       | - Drift (SQLite)           |  |
|                       | - Local Notifications      |  |
|                       | - Dio HTTP Client          |  |
|                       +-------------+--------------+  |
+-------------------------------------|-----------------+
                                      | HTTP POST /api/v1/idiomize (local network)
                                      | { "spanish_phrase": "..." }
+-------------------------------------v-----------------+
|           Stateless Backend (Python FastAPI)          |
|  - Input validation (Pydantic)                        |
|  - Prompt injection & output formatting               |
|  - Gemini SDK (`gemini-3-flash-preview`)              |
+-------------------------------------------------------+
```

## 2. Technology Stack

### 2.1 Mobile Application (Android)
- **Framework:** Flutter (Dart, stable channel).
- **State Management:** Riverpod for reactive UI updates driven by Drift database streams.
- **Local Database:** **Drift** (`drift`, `sqlite3_flutter_libs`, `path_provider`) for type-safe SQLite persistence and reactive `Stream` queries.
- **Local Notifications:** `flutter_local_notifications` + `timezone` for scheduling silent, exact-time daytime notifications.
- **Networking:** `dio` for HTTP communication with timeout and error interceptors.

### 2.2 Backend Service
- **Framework:** Python 3.11+ with **FastAPI** and `uvicorn`.
- **LLM Integration:** Google Gemini model `gemini-3-flash-preview`, called by the local FastAPI service. Keep the Gemini API key in a local environment variable; never include it in the mobile app.
- **Execution:** Run the FastAPI service locally during development and pilot use. No remote hosting or deployment is part of the project.

The Android app must be configured to reach the locally running API. The Android emulator can use the host-machine address `10.0.2.2`; a physical Android device needs a reachable address for the development machine, such as its address on the same local network.

## 3. Local Database Schema (Drift / SQLite)

### Table: `phrases`
Stores all user-created phrases and their lifecycle metadata.

| Column | Drift Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | `IntColumn` | `PRIMARY KEY, AUTOINCREMENT` | Unique local identifier |
| `spanish_text` | `TextColumn` | `NOT NULL` | Original Spanish phrase entered by user |
| `english_text` | `TextColumn` | `NOT NULL` | Idiomatic English translation from API |
| `status` | `TextColumn` | `NOT NULL` | Enum: `'registered'`, `'active'`, `'learned'` |
| `created_at` | `DateTimeColumn` | `NOT NULL` | Timestamp of creation (governs FIFO order) |
| `activated_at` | `DateTimeColumn` | `NULLABLE` | Timestamp when promoted to `'active'` |
| `learned_at` | `DateTimeColumn` | `NULLABLE` | Timestamp when passed in nightly test |
| `last_notification_scheduled_date` | `TextColumn` | `NULLABLE` | Device-local `YYYY-MM-DD` date on which this phrase was last scheduled; operational marker, not notification history |

### Table: `test_state`
Stores only the date of the most recently started test session. This singleton marker prevents a second test on the same day; it is overwritten on a later test day and does not retain test history.

| Column | Drift Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | `IntColumn` | `PRIMARY KEY` | Singleton row identifier (`1`) |
| `test_started_date` | `TextColumn` | `NULLABLE` | Device-local calendar date of the most recently started test; null until the first test |

Test snapshots, answers, and scores are held in memory only and are discarded when the session ends or the app closes. Correct answers persist only through the corresponding phrase's `learned` status.

## 4. Android Permissions & Manifest Requirements
- `android.permission.INTERNET`: Required for API translation calls.
- `android.permission.POST_NOTIFICATIONS`: Required on Android 13+ (API 33+) to display passive notifications.
- `android.permission.SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`: Ensures notifications fire reliably within the `09:00` – `18:00` window. Use the exact-alarm permission supported by the selected notification plugin and continue functioning in a degraded scheduling mode when it is denied.
- `android.permission.RECEIVE_BOOT_COMPLETED`: Re-registers scheduled local notifications if the device reboots.