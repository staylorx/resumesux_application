---
id: RSUX-11
title: 'Barrel `lib/resumesux_application.dart`: bare `library;`, no error-style doc,'
status: Done
assignee: []
created_date: '2026-12-20T00:52:26Z'
updated_date: '2026-12-31T22:07:23Z'
field_updated_at:
  status: '2026-12-31T22:07:23.717Z'
  content: '2026-12-31T22:07:23.717Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/resumesux_application.dart
  - CHANGELOG.md
ordinal: 11000
workflow_history:
  - at: '2026-12-31T22:07:23Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Barrel `lib/resumesux_application.dart`: bare `library;`, no error-style doc,
re-exports the whole domain barrel.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-11: barrel doc comment added (code commit ac91823). `lib/resumesux_application.dart` no longer opens with a bare `library;` — a library doc comment now names the package, states that the barrel re-exports the whole `resumesux_domain` barrel so one import covers both layers (the same shape `bpmn_application` and `circuit_planner_core` use), and declares the error style per bible §4.9/§10.20: FP-style tuples, every repository, service and use-case call returns `TaskEither<Failure, T>`; `.run()` it for `Future<Either<Failure, T>>`. The "re-exports the whole domain barrel" clause is documented, not narrowed: the domain package publishes its own barrel and the dictionary-style re-export is the estate's composition shape, so no export line changed. No code changed. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_1916ad38
created: 2026-12-31T22:07:23Z

---

2026-12-31 (job card-t_1916ad38): RSUX-11 fixed in commit ac91823. `lib/resumesux_application.dart` now carries a library doc comment declaring the FP-style-tuple error style (§4.9/§10.20) and the deliberate whole-domain-barrel re-export in place of the bare `library;`. No export lines and no code changed. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`lib/resumesux_application.dart` barrel doc comment added (RSUX-11): declares FP-style tuples (`TaskEither<Failure, T>`, `.run()` for `Future<Either<Failure, T>>`), documents the deliberate re-export of the `resumesux_domain` barrel; no code or export change. Gate green: analyze clean, 30 tests pass, format 0 changed across 62 files.
<!-- SECTION:FINAL_SUMMARY:END -->
