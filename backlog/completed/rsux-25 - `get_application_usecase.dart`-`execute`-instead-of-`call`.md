---
id: RSUX-25
title: '`get_application_usecase.dart`: `execute()` instead of `call()`,'
status: Done
assignee: []
created_date: '2026-12-20T00:52:33Z'
updated_date: '2027-01-01T06:14:32Z'
field_updated_at:
  content: '2027-01-01T06:14:32.082Z'
  status: '2027-01-01T06:14:32.082Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/get_application_usecase.dart
  - lib/resumesux_application.dart
  - CHANGELOG.md
ordinal: 25000
workflow_history:
  - at: '2027-01-01T06:14:32Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`get_application_usecase.dart`: `execute()` instead of `call()`,
undocumented, absent from the barrel.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-25: fixable defect per bible §1.3/§10.15a (use case entry point is `call()`), so no DEVIATIONS.md entry. Renamed `GetApplicationUseCase.execute` to `call()` in lib/src/usecases/get_application_usecase.dart (the {required String applicationHandle} named param from RSUX-24 kept) and updated the method doc to name [applicationHandle]. Added the missing barrel export in lib/resumesux_application.dart. The class/constructor/method `///` docs the item also flagged were already in place since 339f9b4 (public-API docs pass). Measure: use-case entry points not named call() -> 1 before (get_application_usecase.dart), 0 after; files in lib/src/usecases/ absent from the barrel containing GetApplicationUseCase -> 1 before, 0 after; no call sites in lib/, bin/, test/ or resumesux_tui. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 69 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_3b45d2ae
created: 2027-01-01T06:14:30Z

---

2026-12-31 (job card-t_3b45d2ae): RSUX-25 fixed in commit 4c94748. lib/src/usecases/get_application_usecase.dart now exposes call({required String applicationHandle}) instead of execute(), with the doc comment naming [applicationHandle], and lib/resumesux_application.dart exports the file. CHANGELOG.md Fixed bullet added. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 69 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
GetApplicationUseCase now uses call() (was execute()) and is exported from the package barrel; docs were already present since 339f9b4. Gate green: analyze clean, 50 tests pass, format 0 changed.
<!-- SECTION:FINAL_SUMMARY:END -->
