---
id: RSUX-26
title: Two `GetJobReqUsecase` classes; `get_jobreq_usercase.dart` (typo) is
status: Done
assignee: []
created_date: '2026-12-20T00:52:34Z'
updated_date: '2027-01-01T06:44:05Z'
field_updated_at:
  content: '2027-01-01T06:44:05.560Z'
  status: '2027-01-01T06:44:05.560Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/get_jobreq_usercase.dart
  - CHANGELOG.md
ordinal: 26000
workflow_history:
  - at: '2027-01-01T06:44:05Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Two `GetJobReqUsecase` classes; `get_jobreq_usercase.dart` (typo) is
unreachable dead code.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-26: fixable defect per bible §1.3/§10.15a (unreachable dead code), so no DEVIATIONS.md entry. Deleted lib/src/usecases/get_jobreq_usercase.dart, a second GetJobReqUsecase class not exported from lib/resumesux_application.dart and imported nowhere (zero references across lib/, bin/, test/ and resumesux_tui/); the exported file-path GetJobReqUsecase in lib/src/usecases/get_job_req_usecase.dart is now the single definition. Measure: files declaring class GetJobReqUsecase -> 2 before, 1 after; references to get_jobreq_usercase -> 3 (all in the deleted file) before, 0 after. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 68 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_72a89c84
created: 2027-01-01T06:44:04Z

---

2026-12-31 (job card-t_72a89c84): RSUX-26 fixed in commit 8fe7cff. Deleted lib/src/usecases/get_jobreq_usercase.dart (dead duplicate GetJobReqUsecase, absent from the barrel, zero importers); lib/src/usecases/get_job_req_usecase.dart is the single GetJobReqUsecase. CHANGELOG.md Fixed bullet added. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 68 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->
