---
id: RSUX-14
title: '`lib/src/failure.dart`: 17 failure classes in one flat non-`sealed` file, no'
status: Done
assignee: []
created_date: '2026-12-20T00:52:28Z'
updated_date: '2027-01-01T01:09:42Z'
field_updated_at:
  content: '2027-01-01T01:09:42.711Z'
  status: '2027-01-01T01:09:42.711Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/failure.dart
  - test/failure_test.dart
  - pubspec.yaml
  - README.md
  - CHANGELOG.md
ordinal: 14000
workflow_history:
  - at: '2027-01-01T01:09:42Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`lib/src/failure.dart`: 17 failure classes in one flat non-`sealed` file, no
`Equatable`; doc cites "dartz" while the code uses `fpdart`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-14: `lib/src/failure.dart` reshaped to bible §4.2. `Failure` is the open `abstract base` root carrying `message` and value equality (`with Equatable`, `props => [message]`; equality comes from the root, leaves declare none); the application layer's 15 leaves are `final` classes closed under the `sealed` `ApplicationFailure` set, so a `switch` over the set is exhaustive. The stale doc comment citing `dartz` now names `fpdart`. Adds `equatable: ^2.1.0` (MIT; ^2.x because `resumesux_domain` constrains `equatable` to `^2.0.7`) and `test/failure_test.dart`. Measured: the file carried 16 failure types (1 root + 15 leaves), not the 17 the item stated.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_ffdb7398
created: 2027-01-01T01:09:40Z

---

2026-12-31 (job card-t_ffdb7398): RSUX-14 fixed in commit 844002b. `lib/src/failure.dart` — root `Failure` is `abstract base class Failure with Equatable` (`props => [message]`), the 15 leaves are `final class ... extends ApplicationFailure` under `sealed class ApplicationFailure extends Failure`, and the doc comment cites `fpdart` instead of `dartz`. `equatable: ^2.1.0` added to `pubspec.yaml` (MIT, inline SPDX label) and to README Dependencies; new `test/failure_test.dart` (5 tests: open root extended by a consumer, 15 leaves, exhaustive switch with no default arm, equality by message, distinct types unequal). A temporary probe leaf made the exhaustive switch fail with `non_exhaustive_switch_expression`, then was reverted. Item said 17 classes; the file carried 16 (1 root + 15 leaves). Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 63 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Failure hierarchy reshaped to bible §4.2 — open `abstract base` root with `Equatable`, `sealed ApplicationFailure` set of 15 `final` leaves, stale `dartz` cite fixed to `fpdart`, `equatable ^2.1.0` added, `test/failure_test.dart` pins the contract. Gate green: analyze clean, 35 tests pass, format 0 changed across 63 files.
<!-- SECTION:FINAL_SUMMARY:END -->
