---
id: RSUX-29
title: '`update` paths pass whole handle-wrapped entities'
status: Done
assignee: []
created_date: '2026-12-20T00:52:36Z'
updated_date: '2027-01-01T08:21:02Z'
field_updated_at:
  status: '2027-01-01T08:21:02.652Z'
  content: '2027-01-01T08:21:02.652Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/update_applicant_usecase.dart
  - lib/src/usecases/update_job_req_usecase.dart
  - test/update_usecases_test.dart
  - CHANGELOG.md
ordinal: 29000
workflow_history:
  - at: '2027-01-01T08:21:02Z'
    author: hermes1-job-card-t_01aeed1a
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`update` paths pass whole handle-wrapped entities.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-29: fixable defect per bible §1.3/§10.15a (use-case params §4.4, entity-qualified handle §1.5), so no DEVIATIONS.md entry. Measured on the tree: exactly two `update` paths passed whole handle-wrapped entities — UpdateApplicantUseCase.call({required ApplicantWithHandle applicantWithHandle}) and UpdateJobReqUseCase.call({required JobReqWithHandle jobReqWithHandle}), both forwarded straight to repository.update(item: ...). Both call() signatures now take the entity-qualified handle String plus the domain entity: UpdateApplicantUseCase.call({required String applicantHandle, required Applicant applicant}) and UpdateJobReqUseCase.call({required String jobReqHandle, required JobReq jobReq}), each building the ApplicantWithHandle / JobReqWithHandle wrapper internally for the repository contract. The generic BasicCrudContract.update({required TWH item}) stays untouched under DEVIATIONS.md entry 3. Zero call sites exist in lib/, bin/, test/ or resumesux_tui/. Added test/update_usecases_test.dart (4 tests: both call signatures, the handle-wrapped entity passed to the repository, Left propagation). Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 59 passed; dart format --output=none --set-exit-if-changed lib test bin -> 71 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_01aeed1a
created: 2027-01-01T08:21:02Z

---

2027-01-01 (job card-t_01aeed1a): RSUX-29 fixed in commit f52665f. UpdateApplicantUseCase.call now takes {required String applicantHandle, required Applicant applicant} and UpdateJobReqUseCase.call takes {required String jobReqHandle, required JobReq jobReq} instead of a whole ApplicantWithHandle / JobReqWithHandle; each builds the wrapper internally for the repository contract (which stays under DEVIATIONS.md entry 3). Added test/update_usecases_test.dart (4 tests). CHANGELOG.md Fixed bullet added. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 59 passed; dart format --output=none --set-exit-if-changed lib test bin -> 71 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
The two update use cases take discrete named params — entity-qualified handle String plus the domain entity — instead of a whole handle-wrapped entity, building the WithHandle wrapper internally for the repository (bible §4.4/§1.5). Added test/update_usecases_test.dart. Gate green: analyze clean, 59 tests pass, format 0 changed across 71 files.
<!-- SECTION:FINAL_SUMMARY:END -->
