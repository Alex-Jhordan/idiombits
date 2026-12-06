# Local Testing Checklist

## 1. Automated Unit Tests (Flutter)
Before the pilot, ensure unit tests pass for all core domain rules:
- [ ] **FIFO Promotion:** Verify that adding 7 phrases sets the first 5 to `active` and the last 2 to `registered`.
- [ ] **Slot Replacement:** Verify that marking 1 `active` phrase as `learned` immediately promotes the oldest `registered` phrase to `active`.
- [ ] **Time Window Boundaries:** Verify phase detection at `00:00:00`, `08:59:59`, `09:00:00`, `17:59:59`, `18:00:00`, and `23:59:59`; verify the test cycle date is the current local calendar date.
- [ ] **First-Launch Permissions:** Deny notification and exact-alarm permissions and verify phrase saving and the offline test still work; verify the UI explains that notifications may be limited.
- [ ] **Single Attempt Enforcement:** Verify starting a test saves only today's date in the singleton `test_state` marker and disables `"Take Test"` for the rest of that date; verify the marker is overwritten on a later test date rather than accumulated as history.
- [ ] **Text Normalization:** Verify case insensitivity, punctuation stripping, and extra whitespace removal during answer grading.
- [ ] **Interrupted Test:** Start a test, answer one phrase correctly, close the app, and verify that the learned transition and date marker persist, the remaining phrases stay active, and no snapshot, answers, score, or test history is stored or recoverable.

## 2. Manual QA on Physical Android Device
Test on at least one physical Android device (especially devices with aggressive battery management like Xiaomi/MIUI, Samsung/OneUI, or Motorola):
- [ ] **Offline Add Phrase:** Turn off Wi-Fi/Mobile Data, attempt to add a phrase, and verify a clear error appears without crashing or clearing the text field.
- [ ] **Offline Nightly Test:** Turn off internet after `18:00`, complete the nightly test, and verify state transitions (`active` $\rightarrow$ `learned` $\rightarrow$ new `active`) persist properly in SQLite.
- [ ] **Lock Screen Notification Visibility:** Verify daytime notifications appear silently on the lock screen with English title and Spanish body.
- [ ] **Test Snapshot Isolation:** Start a test with 5 active phrases and 2 in queue; answer #1 correctly and confirm the test still ends at #5 without pulling the newly promoted phrase into the active test.
- [ ] **Autocorrect Disabled:** Confirm the Android keyboard does not display predictive word suggestions during the nightly test input.

## 3. Local API and Pilot Checks
- [ ] Configure `LLM_API_KEY` in the local environment used to run FastAPI.
- [ ] Run the API locally and verify `POST /api/v1/idiomize` returns a valid translation.
- [ ] Confirm the API does not persist phrase data or request payloads.
- [ ] Confirm each pilot phone can reach the locally running API during phrase creation.

## 4. Pilot Run
- [ ] Run the app and API locally with three acquaintances for one week; connect their phones to the same local network as the computer running the API.
- [ ] Observe whether participants can recall phrases after daytime exposure using the nightly test.
- [ ] Observe the session score shown in the app and ask participants whether the notifications helped them remember the phrases; note any notification fatigue. The app must not save scores or answer history.