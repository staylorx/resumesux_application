---
id: RSUX-20
title: Hand-rolled document-store in `database_service.dart` (`Map<String, dynamic>`,
status: Done
assignee: []
created_date: '2026-12-20T00:52:31Z'
updated_date: '2027-01-01T04:14:45Z'
field_updated_at:
  status: '2027-01-01T04:14:45.813Z'
  content: '2027-01-01T04:14:45.813Z'
labels:
  - deviation
dependencies: []
modified_files:
  - DEVIATIONS.md
  - CHANGELOG.md
ordinal: 20000
workflow_history:
  - at: '2027-01-01T04:14:45Z'
    author: hermes1-job-card-t_c09b3586
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Hand-rolled document-store in `database_service.dart` (`Map<String, dynamic>`,
`dynamic transaction`) standing in for drift/sembast.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-20: recorded as a stated and accepted deviation per bible §1.3/§10.15a; the item's `dynamic transaction` clause was already closed by 027dbd4 (RSUX-17). DEVIATIONS.md gains entry 4: `lib/src/services/database_service.dart` declares a hand-rolled, driver-neutral document-store port — `DatabaseService`, six methods (`initialize`, `put`, `get`, `find`, `drop`, `delete`) over `Map<String, dynamic>` documents keyed by `storeName`/`key` with an opaque `Object? transaction` handle — where bible §5.3/§5.4 name `drift` for sqlite3 persistence and `sembast` as the default pure-Dart embedded file store. Measured on the tree: the only references are the abstract declaration and the barrel export (`lib/resumesux_application.dart`), with no call site in `lib/`, `bin/`, `test/` or `resumesux_tui`, and no `drift`/`sembast`/`sqlite3` in `pubspec.yaml` or the committed `pubspec.lock`; `grep -rn '\bdynamic\b' lib/src/services/database_service.dart` matches only the `Map<String, dynamic>` document values. This is a contracts-only pure-Dart application-layer package (§3.6 — a package publishing no adapter ships the contracts and the implementation is the consumer's), so no store is hand-rolled here to substitute for sembast/drift: the port is the seam a consumer's adapter implements, and the store rule binds that adapter, not this contract. No code changed. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 37 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_c09b3586
created: 2027-01-01T04:14:45Z

---

2026-12-31 (job card-t_c09b3586): RSUX-20 recorded as a deliberate deviation per bible §1.3/§10.15a in commit 2910c01. New `DEVIATIONS.md` entry 4: `DatabaseService` (`lib/src/services/database_service.dart`) is a hand-rolled, driver-neutral document-store port (six methods over `Map<String, dynamic>` documents keyed by `storeName`/`key`, opaque `Object? transaction` handles) rather than a `drift`/`sembast` store (bible §5.3, §5.4, §5.2), because this contracts-only pure-Dart application package ships no adapter implementation or call site (§3.6) — only the abstract declaration and the barrel export exist, and no `drift`/`sembast`/`sqlite3` dependency appears in `pubspec.yaml` or the committed lock. The item's `dynamic transaction` clause was already closed in RSUX-17 (027dbd4: `Object?` on all five transaction-taking methods). `CHANGELOG.md` Unreleased `### Decisions` bullet added. No code changed. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 37 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
DatabaseService hand-rolled document-store port recorded as accepted deviation (DEVIATIONS.md entry 4, bible §5.3/§5.4/§5.2) with a CHANGELOG Decisions bullet; the `dynamic transaction` clause was already closed in RSUX-17; no code changed. Gate green: analyze clean, 37 tests pass, format 0 changed across 62 files.
<!-- SECTION:FINAL_SUMMARY:END -->
