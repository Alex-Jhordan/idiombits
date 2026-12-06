# UI/UX Design Specification

## 1. Design Principles
- **Minimalist & Fast:** Zero onboarding walls, no login screens, and immediate access to phrase capture.
- **Clear Temporal Feedback:** The user must immediately understand whether the app is in daytime passive mode or nighttime test mode.

## 2. Screen Inventory

### 2.1 Permission Setup Screen (First Launch Only)
- **Trigger:** Shown once on initial app launch if `POST_NOTIFICATIONS` or exact alarm permissions are not yet granted.
- **Elements:**
  - Brief explanation: *"To show your daily phrases on your lock screen between 9:00 AM and 6:00 PM, allow notifications and exact reminders."*
  - Primary CTA: `"Enable Permissions"` (triggers Android system permission dialogs).
  - Secondary CTA: `"Continue"` (proceeds to Home Screen).

### 2.2 Home Screen
The main hub of the application, structured from top to bottom:
1. **Top Action Card (Nightly Test Banner):**
   - Displays current mode status:
     - *During `09:00` – `17:59`:* `"Passive mode active. Test unlocks at 6:00 PM."` + Disabled `"Take Test"` button.
     - *During `18:00` – `23:59` (Eligible):* `"Ready for your daily recall (X phrases)."` + Enabled Primary `"Take Test"` button.
     - *During `18:00` – `23:59` (Attempted):* `"Today's test has been used. Come back tomorrow at 6:00 PM."` + Disabled `"Test Used"` button.
     - *During `18:00` – `23:59` (No active phrases):* `"Add phrases to start learning."` + Disabled `"Take Test"` button.
     - *During `00:00` – `08:59`:* `"Notifications start at 9:00 AM. Your test opens at 6:00 PM."` + Disabled `"Take Test"` button.
2. **Filter Tabs:**
   - `Active (X/5)` — Default selected tab.
   - `Queue (X)` — Phrases in `registered` state.
   - `Learned (X)` — Phrases in `learned` state.
3. **Phrase List:**
   - Each card displays:
     - **Primary Text:** Idiomatic English phrase (bold).
     - **Secondary Text:** Original Spanish phrase (muted).
     - **Action:** Swipe-to-delete or trash icon with confirmation.
4. **Floating Action Button (FAB):**
   - `+ Add Phrase` button anchored at the bottom right.

### 2.3 Add Phrase Bottom Sheet / Modal
- **Elements:**
  - Title: `"New Phrase in Spanish"`
  - Text Input: Multi-line input with placeholder `"e.g., Me quedé sin batería en el camino"` (max 200 chars).
  - Submit Button: `"Translate & Save"`
- **UI States:**
  - **Loading:** Disables input, shows spinner inside button (`"Adapting..."`).
  - **Offline / Error:** Shows inline red banner (`"No internet connection. Connect to translate and save."`) while preserving the typed text.
  - **Success:** Closes modal, shows brief snackbar (`"Phrase added"`), and updates Home list reactively.

### 2.4 Active Recall Test Screen
- **Behavior:** Intercepts back navigation with a confirmation dialog (*"If you exit now, you won't be able to resume or restart today's test. Exit?"*) because the one-date attempt marker is saved upon entering. Confirmed exit or app process termination ends the session. Temporary backgrounding or system interruptions do not consume the session if the app process remains alive. The test snapshot, answers, and score are not persisted.
- **Elements:**
  - Progress indicator: `"Phrase 1 of 5"`
  - Prompt Card: Displays the Spanish phrase clearly.
  - Answer Text Field: Auto-focused English text input (`autocorrect: false`, `enableSuggestions: false` to prevent keyboard auto-fill from giving away answers).
  - Primary CTA: `"Check Answer"`
- **Feedback State (Post-Check):**
  - **Correct:** Green highlight + `"Correct! Moved to Learned."` The state change is saved immediately, then show `"Next"`.
  - **Incorrect:** Red highlight + `"Not quite. Expected:"` displaying the exact `english_text` + `"Next"` button.
- **Completion Summary View:**
  - Displays the session's in-memory score (e.g., `"3 of 5 learned today"`) and `"Back to Home"` button. The score is not saved.