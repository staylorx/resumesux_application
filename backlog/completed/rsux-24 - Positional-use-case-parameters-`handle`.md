---
id: RSUX-24
title: Positional use-case parameters (`handle`)
status: Done
assignee: []
created_date: '2026-12-20T00:52:33Z'
updated_date: '2027-01-01T05:45:10Z'
field_updated_at:
  content: '2027-01-01T05:45:10.066Z'
  status: '2027-01-01T05:45:10.065Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/get_applicant_usecase.dart
  - lib/src/usecases/get_application_usecase.dart
  - lib/src/usecases/get_jobreq_usercase.dart
  - CHANGELOG.md
  - DEVIATIONS.md
ordinal: 24000
workflow_history:
  - at: '2027-01-01T05:45:10Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Positional use-case parameters (`handle`).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-24: fixable defect per bible §1.3/§10.15a (named params §2.5, entity-qualified handles §1.5), so no DEVIATIONS.md entry. Converted the three use cases that took a single positional bare `handle` to required named, entity-qualified params: GetApplicantUsecase.call({required String applicantHandle}), GetApplicationUseCase.execute({required String applicationHandle}), GetJobReqUsecase.call({required String jobReqHandle}) in get_jobreq_usercase.dart. Measure: use-case signatures opening with a positional String parameter -> 3 before (get_applicant_usecase.dart, get_application_usecase.dart, get_jobreq_usercase.dart), 0 after; no call sites in lib/, bin/, test/ or resumesux_tui. Repository contracts untouched (generic {required TH handle}, DEVIATIONS.md entry 3 refreshed to drop the RSUX-24 pointer). Remaining named bare-`handle` use cases (remove_applicant_usecase.dart, remove_jobreq_usecase.dart) filed as RSUX-42. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 69 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_b4443d32
created: 2027-01-01T05:44:55Z

---

2026-12-31 (job card-t_b4443d32): RSUX-24 fixed in commit 9519f2e. lib/src/usecases/get_applicant_usecase.dart, get_application_usecase.dart and get_jobreq_usercase.dart now take {required String applicantHandle} / {required String applicationHandle} / {required String jobReqHandle} instead of a positional bare handle. CHANGELOG.md Fixed bullet added; DEVIATIONS.md entry 3 refreshed; RSUX-42 filed for the two named bare-handle remove use cases. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 69 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Converted the three positional bare-`handle` use-case params to required named, entity-qualified params (applicantHandle, applicationHandle, jobReqHandle) per bible §2.5/§1.5. Gate green: analyze clean, 50 tests pass, format 0 changed.
<!-- SECTION:FINAL_SUMMARY:END -->
