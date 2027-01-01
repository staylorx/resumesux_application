---
id: RSUX-17
title: '`dynamic get db` in `repositories/transaction.dart`; `dynamic transaction` on'
status: Done
assignee: []
created_date: '2026-12-20T00:52:29Z'
updated_date: '2027-01-01T02:39:29Z'
field_updated_at:
  status: '2027-01-01T02:39:29.499Z'
  content: '2027-01-01T02:39:29.499Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/repositories/transaction.dart
  - lib/src/services/database_service.dart
  - CHANGELOG.md
ordinal: 17000
workflow_history:
  - at: '2027-01-01T02:39:29Z'
    author: hermes1-job-card-t_3a633d4d
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`dynamic get db` in `repositories/transaction.dart`; `dynamic transaction` on
every `DatabaseService` method.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-17: fixed as a fixable defect per bible §1.3/§10.15a (no `DEVIATIONS.md` entry). `lib/src/repositories/transaction.dart` — `dynamic get db` is now `Object get db` (doc says opaque, driver-specific handle). `lib/src/services/database_service.dart` — the `transaction` parameter on all five methods (`put`, `get`, `find`, `drop`, `delete`) is now `Object?`. Both are opaque driver handles the application layer never inspects; the contract keeps static checking and implementers cast to their concrete driver type at their own boundary. Measured: `dynamic transaction` occurred 5 times (one per method); `grep -rn '\bdynamic\b'` on both files now matches only the `Map<String, dynamic>` document values. No implementation or call site of `Transaction`/`DatabaseService` exists in this package or the sibling `resumesux_domain`, and `resumesux_tui` does not reference them, so no other file changed. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_3a633d4d
created: 2027-01-01T02:39:29Z

---

2026-12-31 (job card-t_3a633d4d): RSUX-17 fixed in commit 027dbd4. `lib/src/repositories/transaction.dart` `dynamic get db` -> `Object get db`; `lib/src/services/database_service.dart` `dynamic transaction` -> `Object? transaction` on all five methods (`put`, `get`, `find`, `drop`, `delete`). Both are opaque driver handles the application layer never inspects; `Object`/`Object?` keep static checking and make implementers cast explicitly. No implementation or call site exists in this package, `resumesux_domain`, or `resumesux_tui`, so nothing else changed. Bible §1.3/§10.15a triage: fixable defect (type-safety), not a must-live-with divergence, so no `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Opaque transaction handles typed `Object`/`Object?` instead of `dynamic` in `Transaction.db` and all five `DatabaseService` methods; no behavior change, no `DEVIATIONS.md` entry. Gate green: analyze clean, 35 tests pass, format 0 changed across 62 files.
<!-- SECTION:FINAL_SUMMARY:END -->
