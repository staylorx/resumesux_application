---
id: RSUX-9
title: '`analysis_options.yaml` diverges from the bible gate: `lints/recommended`'
status: Done
assignee: []
created_date: '2026-12-20T00:52:25Z'
updated_date: '2026-12-31T20:57:09Z'
field_updated_at:
  content: '2026-12-31T20:57:09.857Z'
  status: '2026-12-31T20:57:09.857Z'
labels:
  - deviation
dependencies: []
modified_files:
  - analysis_options.yaml
  - lib/src/usecases/extract_jobreq_from_file_usecase.dart
  - CHANGELOG.md
ordinal: 9000
workflow_history:
  - at: '2026-12-31T20:57:09Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`analysis_options.yaml` diverges from the bible gate: `lints/recommended`
base, no `public_member_api_docs`, `todo` not `error`, `invalid_assignment:
warning`, and `prefer_const_constructors` both enabled and ignored.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Two of the clauses this card lists are stale: the root `analysis_options.yaml` has carried `public_member_api_docs: true` (:44) and `todo: error` (:19) since commit 339f9b4 (2026-10-08); the audit snapshot behind the card was d4c1026 (2026-02-23), where `todo` was commented out and the doc lint absent (closed on RSUX-7, job card-t_fe883cfb). The remaining divergence against the bible gate still stands: `lints/recommended` base instead of the bible's rule set, `invalid_assignment: warning` (:20), and `prefer_const_constructors` enabled under `linter.rules` (:43) while its diagnostic is `ignore` under `analyzer.errors` (:23). Recorded 2026-12-31.

RSUX-9: remaining divergence fixed against the bible gate. The `lints/recommended` clause was stale — the bible's own `example/analysis_options.yaml` includes `package:lints/recommended.yaml`. Root `analysis_options.yaml` now carries the bible gate shape only: lints/recommended include, `exclude: build/**`, `strict-casts`/`strict-inference`/`strict-raw-types`, `todo: error`, and linter enables `always_declare_return_types`, `annotate_overrides`, `avoid_print`, `cancel_subscriptions`, `close_sinks`, `prefer_const_constructors`, `public_member_api_docs`. Removed: `invalid_assignment: warning`, `missing_return: error`, `dead_code: info`, `prefer_const_constructors: ignore` (which cancelled the enabled rule), the obsolete `strong-mode` block and the commented `custom_lint` block. Removing the ignore surfaced 2 `prefer_const_constructors` infos in `lib/src/usecases/extract_jobreq_from_file_usecase.dart` (`ValidationFailure`, `ParsingFailure`), both fixed with `const`. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. The nested `resumesux_tui/analysis_options.yaml` is RSUX-40 and was not touched.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_66ea174d
created: 2026-12-31T20:57:09Z

---

2026-12-31 (job card-t_66ea174d): RSUX-9 fixed in commit 23b1b04. `analysis_options.yaml` trimmed to the bible gate (removed the severity overrides, the `prefer_const_constructors` ignore, obsolete `strong-mode` and commented `custom_lint`; kept `lints/recommended` — the bible example uses the same base). Removing the ignore surfaced 2 `prefer_const_constructors` infos in `lib/src/usecases/extract_jobreq_from_file_usecase.dart`, fixed with `const`. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package with no binary/store artifact; the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`analysis_options.yaml` aligned with the bible analyzer gate (RSUX-9): severity overrides and the `prefer_const_constructors: ignore` removed, 2 const fixes in `extract_jobreq_from_file_usecase.dart`; `lints/recommended` kept (same base as the bible example). Gate green: analyze clean, 30 tests pass, format 0 changed across 62 files. Nested `resumesux_tui` gate remains RSUX-40.
<!-- SECTION:FINAL_SUMMARY:END -->
