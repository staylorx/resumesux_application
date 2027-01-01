---
id: RSUX-19
title: '`UnitOfWork` exposes manual `commit()`/`rollback()` besides `run()`'
status: Done
assignee: []
created_date: '2026-12-20T00:52:30Z'
updated_date: '2027-01-01T03:39:29Z'
field_updated_at:
  content: '2027-01-01T03:39:29.080Z'
  status: '2027-01-01T03:39:29.080Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/repositories/unit_of_work.dart
  - lib/src/repositories/transaction.dart
  - lib/resumesux_application.dart
  - test/unit_of_work_test.dart
  - CHANGELOG.md
ordinal: 19000
workflow_history:
  - at: '2027-01-01T03:39:29Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`UnitOfWork` exposes manual `commit()`/`rollback()` besides `run()`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-19: fixable defect per bible §1.3/§10.15a (code clearly in the wrong, not a must-live-with divergence), so no `DEVIATIONS.md` entry. `lib/src/repositories/unit_of_work.dart` declared an `abstract class UnitOfWork` with `run()`, `commit()` and `rollback()` over a `Transaction` handle. Bible §5.5 makes the transaction seam a function type — take a body, run it, answer with the body's own result (rollback is a value, not an exception) — and §5.6 has the adapter publish the open unit for the duration of the body rather than hand a transaction handle to the operation. Replaced the class with `typedef UnitOfWork = TaskEither<Failure, T> Function<T>({required TaskEither<Failure, T> Function() body});` (the repo's declared unrun-`TaskEither` seam, DEVIATIONS entry 1). The manual `commit()`/`rollback()` and the `Transaction` handle are gone, and `lib/src/repositories/transaction.dart` plus its barrel export were deleted: nothing in this package, `resumesux_domain`, or `resumesux_tui` referenced `Transaction` or `UnitOfWork` after the seam change. Added `test/unit_of_work_test.dart` (a generic function assigns to `UnitOfWork`; a `Left` body failure travels as a value). Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 37 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary or store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_f76cc5db
created: 2027-01-01T03:39:24Z

---

2026-12-31 (job card-t_f76cc5db): RSUX-19 fixed in commit a9598f1. `UnitOfWork` (`lib/src/repositories/unit_of_work.dart`) is now a function type taking a `body` and answering with the body's own `TaskEither<Failure, T>`; manual `commit()`/`rollback()` and the `Transaction` handle are removed, and the dead `lib/src/repositories/transaction.dart` plus its barrel export are deleted. `test/unit_of_work_test.dart` added (2 tests). Bible §1.3/§10.15a triage: fixable defect -> code fix, no `DEVIATIONS.md` entry. `CHANGELOG.md` Unreleased Fixed bullet added. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 37 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`UnitOfWork` is now the bible §5.5 body-taking function type (`TaskEither<Failure, T> Function<T>({required TaskEither<Failure, T> Function() body})`); manual `commit()`/`rollback()` and the dead `Transaction` contract removed. Gate green: analyze clean, 37 tests pass, format 0 changed across 62 files.
<!-- SECTION:FINAL_SUMMARY:END -->
