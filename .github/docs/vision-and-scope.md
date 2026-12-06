# Vision and Scope

## 1. Problem Statement
Language learners frequently encounter everyday situations, thoughts, or expressions in Spanish that they do not know how to express naturally in English. Traditional language apps rely on generic, pre-built curricula that rarely match the user's immediate real-life communication needs, leading to low retention and passive disengagement.

## 2. Product Vision
A lightweight, zero-friction Android mobile application that turns a user's personal Spanish thoughts into natural, everyday English expressions, reinforcing them through passive lock-screen notifications during the day and a single-attempt active recall session at night.

## 3. Core Pillars
1. **Personal Phrase Capture:** Users manually input phrases or ideas in Spanish that they want to learn how to say in English.
2. **Idiomatic Adaptation:** An AI service translates and adapts the Spanish input into natural, colloquial/everyday English (avoiding literal robotic translations).
3. **Passive Exposure:** Silent local push notifications display the active phrases on the device lock screen between `09:00` and `18:00` without requiring the user to open the app.
4. **Nightly Active Recall:** From `18:00` until midnight, one test session per calendar day becomes available. The user answers each active phrase once; correct phrases are immediately marked learned and leave the daytime rotation.

## 4. Validation Goals
- Run an initial, small pilot with three acquaintances to learn whether seeing a phrase and its translation in silent daytime notifications helps them remember and reproduce it.
- Run the pilot for one week and use each session's in-memory score as a practical signal of recall, alongside brief feedback from the three participants. The app does not retain test scores or answer history.
- Treat this pilot as early qualitative validation, not as statistical evidence that the method works for users generally.

## 5. Out of Scope
To validate the core loop without over-engineering, the following features are explicitly excluded:
- User authentication, accounts, or cloud synchronization.
- Multi-day Spaced Repetition System (SRS) intervals (e.g., SM-2 / FSRS algorithms).
- Audio playback (Text-to-Speech), voice input (Speech-to-Text), or phonetic transcriptions.
- Home screen widgets or interactive notification action buttons.
- English-to-Spanish input (input is strictly restricted to Spanish).
- Monetization, paywalls, or Google Play Store distribution.
- Public deployment or distribution of the mobile app or API as part of this project.