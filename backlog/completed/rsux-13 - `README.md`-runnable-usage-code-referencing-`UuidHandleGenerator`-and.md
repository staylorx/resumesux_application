---
id: RSUX-13
title: '`README.md`: runnable usage code referencing `UuidHandleGenerator()` and'
status: Done
assignee: []
created_date: '2026-12-20T00:52:27Z'
updated_date: '2027-01-01T00:03:08Z'
field_updated_at:
  content: '2027-01-01T00:03:08.565Z'
  status: '2027-01-01T00:03:08.565Z'
labels:
  - deviation
dependencies: []
modified_files:
  - README.md
  - CHANGELOG.md
ordinal: 13000
workflow_history:
  - at: '2027-01-01T00:03:08Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`README.md`: runnable usage code referencing `UuidHandleGenerator()` and
`ApplicantRepositoryImpl()` (neither exists), plus an "Architecture" section
restating doctrine.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-13: README brought back to the bible §1.6 README contract. Removed the `## Architecture` section (restated doctrine the bible owns — D.R.Y.) and the `## Usage` snippet whose symbols do not exist in the package (`UuidHandleGenerator()`, `ApplicantRepositoryImpl()`, `CreateApplicantUseCase`); example code belongs in tests or `example/`, not README prose (§2.8). Replaced with a `## Getting started` block of commands verified against the tree (`dart pub get`, `dart test`, `dart run bin/resumesux.dart --help`), a pointer to `AGENTS.md` and the bible, and a `## Dependencies` list naming every runtime dependency in `pubspec.yaml`. No code changed. Pending human paste: `AGENTS.md` (protected instruction file) still says `dart run resumesux --help`, which fails (`Could not find package resumesux`); exact replacement in the Comment.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_f5a9f2bf
created: 2027-01-01T00:03:06Z

---

2026-12-31 (job card-t_f5a9f2bf): RSUX-13 fixed in commit e46a5e1. README.md: dropped `## Architecture` and the non-compiling `## Usage` snippet (references to `UuidHandleGenerator()`, `ApplicantRepositoryImpl()`, `CreateApplicantUseCase` — none exist in `lib/`), added `## Getting started` with commands run on the tree (`dart pub get`; `dart test` -> 30 passed; `dart run bin/resumesux.dart --help` -> usage text) and a Docs pointer, completed `## Dependencies` from `pubspec.yaml`. No code changed. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. Pending human paste — AGENTS.md is a protected instruction file and cannot be written unattended: replace the line "Runnable CLI: `bin/resumesux.dart` (`dart run resumesux --help`)." with "Runnable CLI: `bin/resumesux.dart` (`dart run bin/resumesux.dart --help`, or `dart run resumesux_application:resumesux --help`)." (verified: `dart run resumesux --help` prints "Could not find package resumesux"). No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
README follows the bible 1.6 contract: Architecture restatement and non-existent-symbol Usage snippet removed; Getting started commands verified; dependency list completed. Pending: one-line AGENTS.md CLI command fix (protected file; paste block in comment). Gate green: analyze clean, 30 tests pass, format 0 changed.
<!-- SECTION:FINAL_SUMMARY:END -->
