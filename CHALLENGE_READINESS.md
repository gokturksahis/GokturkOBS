# Swift Student Challenge 2027 Readiness

## Current Experience

Select the shared **GokturkOBS Challenge** scheme in Xcode 27.2 and run on macOS.
The scheme supplies `--challenge`, which routes directly to the standalone English
experience.

Challenge mode:

- uses only fictional data compiled into the app;
- requires no account or sign-in;
- does not start session recovery or call production loaders;
- has no challenge-path dependency on network availability;
- is understandable through a short Today → Assignments → Progress walkthrough;
- uses semantic fonts, adaptable layouts, accessibility labels, and redundant status
  indicators.

## Official Requirements Checked

The implementation decisions were checked against Apple’s official Swift Student
Challenge and eligibility pages on 2026-12-01:

- <https://developer.apple.com/swift-student-challenge/>
- <https://developer.apple.com/swift-student-challenge/eligibility/>
- <https://developer.apple.com/swift-student-challenge/policy/>

Final submission decisions must be rechecked against the live rules immediately before
submission. This document does not replace Apple’s terms.

## Verification

- [x] Builds with Xcode 27.2
- [x] Shared challenge scheme
- [x] English challenge UI
- [x] Fictional sample data
- [x] No challenge authentication
- [x] No challenge-path network calls
- [x] 33 unit tests passing
- [x] Production authentication path preserved
- [ ] Complete light/dark visual inspection
- [ ] Complete minimum and wide window inspection
- [ ] Complete keyboard-only and VoiceOver walkthrough
- [ ] Capture final challenge screenshots
- [ ] Measure final ZIP and confirm it is below the current limit
- [ ] Confirm the packaged entry point launches challenge mode outside Xcode
- [ ] Student writes and verifies all application responses

## Known Packaging Decision

The current challenge entry point is selected by the shared scheme’s launch argument.
Before submission, package the project exactly as Apple requests and verify the
reviewer’s launch path. If the packaged app must open directly rather than through the
scheme, create a dedicated challenge target or build configuration so challenge mode
is the binary’s default. Do not rely on an undocumented reviewer step.

