---
id: RSUX-32
title: AI-generation use cases write side effects inside `.map()`
status: Done
assignee: []
created_date: '2026-12-20T00:52:37Z'
updated_date: '2027-01-01T09:53:45Z'
field_updated_at:
  content: '2027-01-01T09:53:45.742Z'
  status: '2027-01-01T09:53:45.742Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/generate_resume_usecase.dart
  - lib/src/usecases/generate_cover_letter_usecase.dart
  - lib/src/usecases/generate_feedback_usecase.dart
  - lib/src/usecases/generate_application_usecase.dart
  - test/generate_document_usecases_test.dart
  - test/generate_application_usecase_test.dart
  - DEVIATIONS.md
  - CHANGELOG.md
ordinal: 32000
workflow_history:
  - at: '2027-01-01T09:53:45Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
AI-generation use cases write side effects inside `.map()`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-32: the four AI-generation use cases wrote side effects inside `.map()` callbacks. `GenerateResumeUseCase`, `GenerateCoverLetterUseCase` and `GenerateFeedbackUseCase` called the optional `setLastAiResponse` repository write inside `.map()` before returning the document; `GenerateApplicationUseCase` wrapped every `progress` call in `.map((_) => progress(...))` / `.map((content) { ...; return content; })`. Each now sequences the side effect in a `flatMap` step, so `.map()` is again only a pure value transform (bible §4.5) and chain laziness is unchanged (nothing runs until `.run()`). Added `test/generate_document_usecases_test.dart` (7 tests: Right returns the document and records the last AI response, Left propagates with the repository untouched, `call()` composes without touching the repository until `run()`), and `test/generate_application_usecase_test.dart` now asserts the exact ordered progress sequence plus no progress before `run()`. `DEVIATIONS.md` entry 5 no longer lists the placement as a queued defect; the progress callback itself stands as the accepted deviation. Fixable defect per bible §1.3/§10.15a, so no new `DEVIATIONS.md` entry.

Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 91 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 74 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_4dc34a47
created: 2027-01-01T09:53:44Z

---

2027-01-01 (job card-t_4dc34a47): RSUX-32 fixed in commit 85b587a. Side effects moved from `.map()` callbacks to `flatMap` effect steps in `generate_resume_usecase.dart`, `generate_cover_letter_usecase.dart`, `generate_feedback_usecase.dart` and `generate_application_usecase.dart`; added `test/generate_document_usecases_test.dart` (7 tests) and extended `test/generate_application_usecase_test.dart` (+1 test, exact ordered progress sequence); `DEVIATIONS.md` entry 5 updated. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 91 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 74 files, 0 changed. No release channel: `publish_to: none`; source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
AI-generation use cases now run their side effects (the three document repositories' setLastAiResponse writes and GenerateApplicationUseCase's progress callbacks) inside flatMap effect steps instead of .map() callbacks; .map stays a pure value transform. 8 new tests, DEVIATIONS.md entry 5 updated. Gate green: analyze clean, 91 tests pass, format 0 changed across 74 files; source on main is the shipped artifact (no release channel).
<!-- SECTION:FINAL_SUMMARY:END -->
