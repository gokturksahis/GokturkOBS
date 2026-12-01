# Renovation Log

## 2026-12-01 — Foundation and Challenge Checkpoint

### Audited

- Built the existing macOS app with Xcode 27.2 before changing behavior.
- Reviewed navigation, dashboard, schedule, homework, exams, assessments, attendance,
  teachers, announcements, events, cafeteria, authentication, Keychain storage, and
  test configuration. Private message contents were intentionally excluded.
- Checked Dynamic Type, VoiceOver labeling, semantic contrast, stable list identity,
  loading/error states, privacy boundaries, and SwiftUI structure.
- Verified the current Swift Student Challenge 2027 requirements on Apple’s official
  website before making submission-specific decisions.

### Changed

- Added an isolated `GokturkOBS Challenge` scheme and an English, fictional,
  deterministic `ChallengeExperienceView`.
- Challenge mode starts without authentication and never calls `AppModel.start()`,
  the OBS client, Keychain recovery, food search, or any network loader.
- Added Today, Schedule, Assignments, Progress, and About challenge screens.
- Added an interactive completion flow; changing an assignment immediately updates
  dashboard priorities.
- Added pure priority resolvers and tests for launch isolation, due-work ordering,
  and subject focus.
- Added a visible Settings destination instead of hiding all controls in the profile
  menu. Existing account, theme, notification, refresh, sample-data, cafeteria
  reprocessing, and export features remain available.
- Kept the production app’s playful voice, including `i am groot` and rotating
  dashboard subtitles. One insulting rare subtitle was replaced with a harmless joke.
- Repaired the unit-test target dependency and macOS test host.
- Fixed five cafeteria regressions uncovered by the repaired tests:
  Turkish diacritic-insensitive lookup, sütlaç classification, overly broad recipe
  aliases, generic pasta candidates, and türlü stemming.

### Verification

- Production Debug build: passed on macOS with Xcode 27.2.
- Challenge Debug build: passed on macOS with Xcode 27.2.
- Swift Testing: 33 of 33 tests passed.
- UI-affecting code still requires a final screenshot-based light/dark and compact
  window review before submission.

### Deferred

- Security build-setting changes require a separate explicit approval checkpoint.
- Full String Catalog extraction and Turkish localization verification.
- Submission packaging, size measurement, final screenshots, and the three-minute
  walkthrough.

