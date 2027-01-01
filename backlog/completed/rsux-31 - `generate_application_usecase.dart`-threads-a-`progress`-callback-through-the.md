---
id: RSUX-31
title: '`generate_application_usecase.dart` threads a `progress` callback through the'
status: Done
assignee: []
created_date: '2026-12-20T00:52:37Z'
updated_date: '2027-01-01T09:23:37Z'
field_updated_at:
  content: '2027-01-01T09:23:37.537Z'
  status: '2027-01-01T09:23:37.537Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/generate_application_usecase.dart
  - test/generate_application_usecase_test.dart
  - DEVIATIONS.md
  - CHANGELOG.md
ordinal: 31000
workflow_history:
  - at: '2027-01-01T09:23:37Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`generate_application_usecase.dart` threads a `progress` callback through the
core; `jobReqId` derived from `Object.hashCode`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-31: two clauses, each triaged per bible §1.3/§10.15a.

1. `jobReqId` derived from `Object.hashCode` (fixed as a fixable defect, no DEVIATIONS.md entry for this half). `lib/src/usecases/generate_application_usecase.dart` derived the key for all six `Save*AiResponseUseCase` calls from `jobReq.hashCode.toString()` — a VM int (64-bit on the VM, a double under dart2js/WASM), not run/platform-stable and collision-prone, and never the business handle (bible §1.5). `call()` now takes `required String jobReqHandle` and passes it as `jobReqId` to all six saves. Measured: zero call sites existed in `lib/`, `bin/`, `test/` or `resumesux_tui` (the only `GenerateApplicationUseCase` reference is the use case file itself). Added `test/generate_application_usecase_test.dart` (3 tests: handle reaches all six saves + Right application, cover/feedback skipped when disabled, resume `Left` propagates with no save).

2. `progress` callback threaded through the core (recorded as a stated and accepted deviation, DEVIATIONS.md entry 5). The bible is silent on progress reporting and gives the state layer only derived loading/data/failure around one call (§1.1, §8.2, §4.4); the callback is a plain Dart function type, the use case imports no Flutter and does no I/O, and the `TaskEither` return carries only the final outcome. Revisit trigger: the TUI adapter ring (`docs/tui-design-spec.md` §6.2) adopting `Stream<TuiProgress>`. The callback calls' placement inside `.map()` stays RSUX-32.

Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 83 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 73 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_387fdd7f
created: 2027-01-01T09:23:35Z

---

2027-01-01 (job card-t_387fdd7f): RSUX-31 triaged in commit bf397bf. `GenerateApplicationUseCase.call()` now takes `{required String jobReqHandle, required JobReq jobReq, ...}` and passes `jobReqHandle` to all six `Save*AiResponseUseCase` calls instead of `jobReq.hashCode.toString()` (fixable defect, bible §1.5). The progress callback is recorded as DEVIATIONS.md entry 5 (bible silent on progress reporting; revisit when the TUI adapter ring adopts `Stream<TuiProgress>`; the calls inside `.map()` stay RSUX-32). Added `test/generate_application_usecase_test.dart` (3 tests). CHANGELOG.md Fixed + Decisions bullets added. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 83 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 73 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Two-clause deviation item triaged: the hashCode-derived jobReqId was a fixable defect (call() now takes jobReqHandle and saves under it; 3 new tests), and the progress callback is recorded as DEVIATIONS.md entry 5 (bible silent; revisit when the TUI adapter ring adopts Stream<TuiProgress>). Gate green: analyze clean, 83 tests pass, format 0 changed across 73 files.
<!-- SECTION:FINAL_SUMMARY:END -->
