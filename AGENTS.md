# Agent Instructions & Workflow Guidelines (AGENTS.md)

This file defines the operational guidelines, project context, and mandatory protocols for AI agents and coding assistants working inside the **IdiomBits** repository (`idiombits-workspace/`).

---

## 1. Core Operating Principles

1. **Specification-Driven Development (SDD):**
   - Do not make major architectural decisions, alter state machines, change database schemas, or introduce new core dependencies without consulting the project specifications located in `.github/docs/`.
   - Before executing non-trivial tasks, review the corresponding documentation file matching the task domain.
   - Respect the product boundaries defined in `vision-and-scope.md`: do **not** add authentication, multi-day SRS intervals, audio/TTS, widgets, or backend persistence.

2. **Task Execution & Status Tracking:**
   - **Do NOT auto-mark tasks as completed.**
   - Do **NOT** update, check off (`[x]`), or annotate task checklists in `TASKLOG.md` or issue boards upon finishing a feature, fix, or refactor.
   - Task completion status must be explicitly verified and updated by the human engineer after manual review and testing.

3. **Codebase Standards & Testing:**
   - **Mobile (`idiombits_mobile/`):** Maintain strict Dart null-safety and type safety. Follow clean feature-first layering, reactive state management with **Riverpod**, and type-safe SQLite persistence via **Drift**. All state mutations affecting `active` phrases must run inside Drift transactions and trigger notification rescheduling.
   - **Backend (`idiombits-api/`):** Maintain strict Python type hints and **Pydantic** validation. Keep the FastAPI service completely **stateless** (zero database or disk logging of user phrases).
   - **Testing:** Write unit tests using `flutter_test` (with in-memory Drift databases for repository/queue logic) and `pytest` / `TestClient` for FastAPI endpoints before considering a feature ready for review.

---

## 2. Documentation Architecture (`.github/docs/`)

All foundational specifications, architecture rules, and functional domain references are located under `.github/docs/` at the root of the workspace:

| Spec File | Purpose & Task Domain |
| :--- | :--- |
| **`vision-and-scope.md`** | Product vision, the four core pillars, validation goals, and explicit out-of-scope boundaries. **Consult before proposing or adding any new feature.** |
| **`software-requirement-specification.md`** | Formal catalog of Functional Requirements (`RF-01`–`RF-15`) and Non-Functional Requirements (`RNF-01`–`RNF-05`), Spanish-only input rules, and Android constraints. **Consult as the single source of truth for expected behavior.** |
| **`architecture-and-tech-stack.md`** | Local-first system topology, Flutter + Drift (SQLite) + FastAPI stack, local table schemas (`phrases`, `test_state`), notification scheduling marker, and Android manifest permissions. **Consult when modifying schemas, dependencies, or Android permissions.** |
| **`domain-logic-and-workflows.md`** | Phrase state machine (`registered` $\rightarrow$ `active` $\rightarrow$ `learned`), 5-slot FIFO promotion algorithm, daily time windows (`09:00`–`18:00` vs. `18:00`–`08:59`), single-attempt cycle rules, notification spacing, and text normalization. **Consult when implementing or debugging business logic.** |
| **`api-contract.md`** | Stateless endpoint specification (`POST /api/v1/idiomize`), JSON request/response schemas, HTTP error codes (`422`, `502`, `504`), and the LLM system prompt. **Consult when editing backend routes, DTOs, or Dio client calls.** |
| **`ui-ux-design.md`** | Screen inventory (Permission Setup, Home, Add Phrase Modal, Active Recall Screen), UI states, microcopy, and keyboard constraints (`autocorrect: false`). **Consult when creating or modifying Flutter widgets and screens.** |
| **`testing-and-release-checklist.md`** | Automated test cases, physical Android device QA checklist (battery savers, offline flows), deployment steps, and release `.apk` build instructions. **Consult when writing tests or preparing builds.** |

---

## 3. Workflow Protocol for Agents

When assigned a task or prompt:

1. **Identify the Task Domain:** Map the request to the relevant specification file(s) in `.github/docs/` and locate the corresponding step in `TASKLOG.md`.
2. **Consult Specifications:** Read the relevant markdown files in `.github/docs/` prior to generating or modifying code to ensure full compliance with existing patterns, naming conventions, and documented boundaries.
3. **Execute Changes:** Write clean, modular, and strictly typed code in `idiombits_mobile/` or `idiombits-api/` adhering to the defined architecture. Whenever modifying Drift tables, remember to regenerate code via `dart run build_runner build --delete-conflicting-outputs`.
4. **Halt Checklist Updates:** Present a concise summary of the changes made and verification steps for the engineer, without modifying completion checkboxes in `TASKLOG.md`.