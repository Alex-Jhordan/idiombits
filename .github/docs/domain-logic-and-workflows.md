# Domain Logic and Workflows

## 1. Phrase State Machine & FIFO Promotion

```text
[User Submits Spanish Text]
            |
            v
   (API Returns English)
            |
            v
    +---------------+       Active count < 5       +---------------+
    |  registered   | ---------------------------> |    active     |
    +---------------+    (Immediate FIFO fill)     +-------+-------+
                                                           |
                                              Correct in Nightly Test
                                                           |
                                                           v
                                                   +---------------+
                                                   |    learned    |
                                                   +---------------+
```

### Promotion Algorithm (`rebalanceActivePool()`)
Executed inside a **Drift database transaction** whenever a phrase is inserted, deleted, or marked as `learned`:
1. Query `SELECT COUNT(*) FROM phrases WHERE status = 'active'`.
2. Calculate `availableSlots = 5 - activeCount`.
3. If `availableSlots > 0`:
   - Query `SELECT * FROM phrases WHERE status = 'registered' ORDER BY created_at ASC LIMIT :availableSlots`.
   - Update selected rows to `status = 'active'` and `activated_at = now()`.
4. Trigger notification scheduler sync. During `09:00`–`18:00`, only the remaining notifications for the updated active pool are scheduled.

## 2. Daily Time Windows & Test Cycle Logic

The application operates on a repeating local 24-hour cycle divided into three mutually exclusive phases:

```text
00:00              09:00                        18:00              23:59
  | Quiet period -----|---- Passive Exposure ------|---- Test Window ---|
  (No test, no alerts)  (Silent Notifications)      (Today's Cycle)
```

### Cycle Identifier Calculation (`getCurrentCycleDate(DateTime now)`)
- Each test cycle is identified by the device-local calendar date on which its test window opens at `18:00`.
- **If `00:00 <= now.time < 09:00`:**
  - Phase: `QUIET_PERIOD`
  - `"Take Test"` button: **Disabled**
  - `cycle_date` = `YYYY-MM-DD` of `now`.
- **If `09:00 <= now.time < 18:00`:**
  - Phase: `PASSIVE_EXPOSURE`
  - `"Take Test"` button: **Disabled**
- **If `18:00 <= now.time < 24:00`:**
  - Phase: `TEST_WINDOW`
  - `cycle_date` = `YYYY-MM-DD` of `now` (Today).

### `"Take Test"` Button Eligibility Rule
The `"Take Test"` button is **Enabled** if and only if ALL three conditions are true:
1. Current phase is `TEST_WINDOW`.
2. `SELECT COUNT(*) FROM phrases WHERE status = 'active'` is `>= 1`.
3. `test_state.test_started_date IS NULL OR test_state.test_started_date != :currentCycleDate`.

Starting the test immediately saves today's date in the single `test_state.test_started_date` marker. Overwrite this marker the next time a test is started on a later date; do not keep an attempt history. The time window limits when a session can start; a session started before midnight may be completed after midnight if the app process remains open. Confirmed navigation/Back exit or app process termination consumes the attempt; the test cannot be resumed or started again that evening. Temporary app backgrounding or system interruptions do not explicitly consume the session if the process remains alive. The phrase snapshot, answers, and score exist only in memory. Any phrases already answered correctly remain learned. Unanswered or incorrect phrases remain active for a future test.

For banner precedence, if no active phrases exist, show the no-active-phrases state. Otherwise, if today's attempt was already started, show the attempted state. Otherwise, show the eligible state inside `18:00–23:59`.

## 3. Passive Notification Distribution Algorithm
- **Window:** `09:00` to `18:00` device-local time.
- **Frequency:** Schedule each active phrase at most once per day, for up to five notifications total.
- **Slot Calculation:** Distribute the $N$ active phrases ($1 \le N \le 5$) evenly across the remaining window, starting no earlier than `max(now + 5 mins, 09:00)` and ending by `17:55`. If no valid time remains, do not schedule notifications for that day.
- **Channel Configuration:**
  - Android Notification Channel ID: `passive_phrase_exposure`
  - Importance: `Importance.low` (displays on lock screen and shade without sound, vibration, or heads-up popups).
- **Rescheduling Rule:** Keep valid pending notifications for phrases that remain active. Cancel only pending notifications in `passive_phrase_exposure` whose active phrase was deleted or is no longer active. Do not cancel and recreate notifications already scheduled for the same phrase and same local date, and do not cancel notifications belonging to other apps or channels.
- **Duplicate Rule:** Duplicate Spanish entries are allowed. There is no uniqueness constraint or duplicate-warning flow.

## 4. Answer Normalization & Grading Logic
When evaluating the user's English input against `phrase.english_text`:

```dart
String normalizeText(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r"[^\w\s]"), '')
      .replaceAll(RegExp(r'\s+'), ' ')     // Collapse multiple spaces
      .trim();
}
```

- **Match Condition:** `normalizeText(userInput) == normalizeText(phrase.englishText)`.
- Ignore case, punctuation, and repeated whitespace only. Do not accept synonyms or expand contractions; the normalized wording must otherwise match.