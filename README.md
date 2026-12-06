# IdiomBits

A lightweight, local-first Android mobile application for acquiring natural, everyday English expressions based on real-life Spanish situations—combining AI idiomatic adaptation, silent daytime lock-screen exposure, and a single-attempt nightly active recall test.

---

## Core Pillars

1. **Personal Phrase Capture:** Input everyday Spanish phrases or thoughts you want to know how to express naturally in English.
2. **Idiomatic Adaptation:** A stateless AI proxy translates your Spanish input into a single, natural, conversational English expression (avoiding literal robotic translations).
3. **Passive Daytime Exposure (`09:00` – `18:00`):** Up to **5 active phrases** are distributed evenly as silent local push notifications on your lock screen throughout the day.
4. **Nightly Active Recall (`18:00` – midnight):** One test session is available each day. The user answers each active phrase once; correct answers immediately move to `learned` and pull the next queued phrase into the 5-slot active pool. Leaving the test consumes that day's session, but already-saved correct answers remain.

---

## Architecture & Tech Stack

IdiomBits is an Android-only, local-first app with a locally run stateless FastAPI proxy. It uses Google Gemini `gemini-3-flash-preview` for translations. There are no user accounts, server-side phrase database, or public deployment. Internet access is needed only for translation requests; the API key remains in the local backend environment.

```text
+-------------------------------------------------------+
|              Android Client (Flutter)                 |
|  - State Management: Riverpod                         |
|  - Local Persistence: Drift (SQLite)                  |
|  - Notifications: flutter_local_notifications         |
|  - HTTP Client: Dio                                   |
+---------------------------|---------------------------+
                            | POST /api/v1/idiomize
                            v
+-------------------------------------------------------+
|     Local Stateless Backend (Python FastAPI)          |
|  - Uses Gemini gemini-3-flash-preview                  |
|  - Keeps the API key outside the mobile app           |
|  - Zero database or phrase persistence                |
+-------------------------------------------------------+
```

## Repository Structure

```text
idiombits-workspace/
├── .github/docs/                            # Project specifications (SDD)
│   ├── vision-and-scope.md
│   ├── software-requirement-specification.md
│   ├── architecture-and-tech-stack.md
│   ├── domain-logic-and-workflows.md
│   ├── api-contract.md
│   ├── ui-ux-design.md
│   └── testing-and-release-checklist.md
├── idiombits-api/                           # Stateless FastAPI translation proxy
├── idiombits_mobile/                        # Flutter Android application
├── AGENTS.md                                # Operational rules for AI coding agents
├── TASKLOG.md                               # Step-by-step implementation roadmap
└── README.md
```

## Getting Started

### 1. Backend Setup (`idiombits-api/`)

**Prerequisites:** Python 3.11+ and a Google Gemini API key.

```bash
cd idiombits-api
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install -r requirements.txt

cp .env.example .env
# Edit .env and set your LLM_API_KEY and LLM_MODEL_NAME

uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Verify the service is running at `http://localhost:8000/health`.

### 2. Mobile App Setup (`idiombits_mobile/`)

**Prerequisites:** Flutter SDK (stable channel) and Android SDK (API 26–35).

```bash
cd idiombits_mobile
flutter pub get

# Generate Drift SQLite database code
dart run build_runner build --delete-conflicting-outputs

# Run on an Android emulator (10.0.2.2 maps to host localhost)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

---

## Documentation & Development Workflow

This project follows **Specification-Driven Development (SDD)**:

- Read [`AGENTS.md`](./AGENTS.md) before making architectural or code changes with AI assistants.
- Follow the sequential implementation plan in [`TASKLOG.md`](./TASKLOG.md).
- Consult the detailed specs inside [`.github/docs/`](./.github/docs/) for state machine rules, database schemas, API contracts, and UI states.