---
id: RSUX-16
title: Two `abstract class Transaction` (`repositories/`, `services/`); the
status: Done
assignee: []
created_date: '2026-12-20T00:52:29Z'
updated_date: '2027-01-01T02:08:15Z'
field_updated_at:
  content: '2027-01-01T02:08:15.872Z'
  status: '2027-01-01T02:08:15.872Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/services/transaction.dart
  - CHANGELOG.md
ordinal: 16000
workflow_history:
  - at: '2027-01-01T02:08:15Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Two `abstract class Transaction` (`repositories/`, `services/`); the
`services/` copy is dead code.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-16: fixable defect per bible §1.3/§10.15a (code clearly in the wrong — a dead duplicate, not a must-live-with divergence), so no DEVIATIONS.md entry. Deleted `lib/src/services/transaction.dart`, a second `abstract class Transaction` (empty body) that nothing imports and the barrel never exports; the live contract is `lib/src/repositories/transaction.dart` (barrel-exported; used by `UnitOfWork` and `BasicCrudContract`). The package now declares one `Transaction` type. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_8174b81e
created: 2027-01-01T02:08:13Z

---

2026-12-31 (job card-t_8174b81e): removed the dead duplicate `Transaction` contract in commit ebe7961. Deleted `lib/src/services/transaction.dart` (empty `abstract class Transaction`, imported nowhere, not exported) and kept `lib/src/repositories/transaction.dart` (barrel-exported; used by `UnitOfWork.run` and `BasicCrudContract`). Bible §1.3/§10.15a triage: fixable defect (dead code) -> queue fix, no `DEVIATIONS.md` entry. `CHANGELOG.md` Unreleased Fixed bullet added. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Dead duplicate `abstract class Transaction` in `lib/src/services/transaction.dart` deleted; the live contract stays in `lib/src/repositories/transaction.dart`. Gate green: analyze clean, 35 tests pass, format 0 changed across 62 files.
<!-- SECTION:FINAL_SUMMARY:END -->
