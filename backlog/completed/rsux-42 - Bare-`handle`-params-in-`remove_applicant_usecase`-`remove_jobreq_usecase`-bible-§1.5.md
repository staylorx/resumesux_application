---
id: RSUX-42
title: >-
  Bare `handle` params in `remove_applicant_usecase` / `remove_jobreq_usecase`
  (bible §1.5)
status: Done
assignee: []
created_date: '2027-01-01T05:44:37Z'
updated_date: '2027-01-01T14:33:22Z'
field_updated_at:
  content: '2027-01-01T14:33:22.366Z'
  status: '2027-01-01T14:33:22.366Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/remove_applicant_usecase.dart
  - lib/src/usecases/remove_jobreq_usecase.dart
  - test/handle_param_naming_test.dart
  - CHANGELOG.md
ordinal: 42000
workflow_history:
  - at: '2027-01-01T05:44:38Z'
    status: To Do
  - at: '2027-01-01T14:33:22Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
RemoveApplicantUsecase.call({required String handle}) and RemoveJobReqUsecase.call({required String handle}) still take an unqualified `handle` in a use-case signature; §1.5 requires business code to qualify the handle by its entity (`applicantHandle`, `jobReqHandle`). They are named params, so outside RSUX-24 (positional use-case params, now closed). Repository contracts keep the bare generic `handle` per DEVIATIONS.md entry 3.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-42: fixable defect per bible §1.3/§10.15a (entity-qualified handles §1.5), so no DEVIATIONS.md entry. RemoveApplicantUseCase.call now takes {required String applicantHandle} and RemoveJobReqUseCase.call {required String jobReqHandle}, each forwarding to the repository contract's generic deleteByHandle(handle:); the contracts stay bare per DEVIATIONS.md entry 3. Measure: use-case signatures declaring a bare `String handle` param -> 2 before (remove_applicant_usecase.dart, remove_jobreq_usecase.dart), 0 after; no call sites in lib/, bin/, test/ or resumesux_tui. Added test/handle_param_naming_test.dart (scans lib/src/usecases/ for a bare `String handle`/`String id` param; revert probe confirmed it red on the old signature). Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> resumesux_application 97 passed, resumesux_tui 67 passed; dart format --output=none --set-exit-if-changed lib test bin -> 76 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_5300e4cf
created: 2027-01-01T14:33:20Z

---

2026-12-31 (job card-t_5300e4cf): RSUX-42 fixed in commit 14f3540. lib/src/usecases/remove_applicant_usecase.dart now takes applicantHandle; lib/src/usecases/remove_jobreq_usecase.dart takes jobReqHandle; test/handle_param_naming_test.dart added as a guard. CHANGELOG.md Fixed bullet added. Repository contracts untouched (DEVIATIONS.md entry 3). Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> resumesux_application 97 passed, resumesux_tui 67 passed; dart format --output=none --set-exit-if-changed lib test bin -> 76 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
RemoveApplicantUseCase.call and RemoveJobReqUseCase.call now take entity-qualified handle params (applicantHandle, jobReqHandle) per bible §1.5, with a handle_param_naming_test guard. Gate green: analyze clean, 97 root + 67 TUI tests pass, format 0 changed.
<!-- SECTION:FINAL_SUMMARY:END -->
