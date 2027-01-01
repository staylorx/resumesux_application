---
id: RSUX-28
title: Use cases taking domain cargo at construction (`applicant`, `jobReq`,
status: Done
assignee: []
created_date: '2026-12-20T00:52:35Z'
updated_date: '2027-01-01T07:51:39Z'
field_updated_at:
  content: '2027-01-01T07:51:39.820Z'
  status: '2027-01-01T07:51:39.820Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/create_application_usecase.dart
  - lib/src/usecases/create_jobreq_usecase.dart
  - test/create_usecases_test.dart
  - CHANGELOG.md
ordinal: 28000
workflow_history:
  - at: '2027-01-01T07:51:39Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Use cases taking domain cargo at construction (`applicant`, `jobReq`,
`resume`, `coverLetter`, `feedback`); some fields unused.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-28: fixable defect per bible §1.3/§10.15a (use-case params / dead fields), so no DEVIATIONS.md entry. Measured on the tree: exactly two use cases took domain cargo at construction — CreateApplicationUseCase and CreateJobReqUseCase (all 26 files under lib/src/usecases/ scanned for constructor fields). Both constructors now take only {required repository, required handleGenerator}; CreateApplicationUseCase.call takes {required Applicant applicant, required JobReq jobReq, required Resume resume, CoverLetter? coverLetter, Feedback? feedback} and drops the unused required outputDir parameter; CreateJobReqUseCase drops its five unused constructor fields (applicant, jobReq, resume, coverLetter, feedback — never read; its call() builds JobReq from title/content/contentType). Bible §4.4: construction takes dependencies, call() takes the business inputs. Zero call sites exist in lib/, bin/, test/ or resumesux_tui/, and neither class is exported from the barrel (barrel unchanged). Added test/create_usecases_test.dart (4 tests: both call signatures, persisted entity fields, Left propagation). Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 55 passed; dart format --output=none --set-exit-if-changed lib test bin -> 70 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_04823946
created: 2027-01-01T07:51:37Z

---

2027-01-01 (job card-t_04823946): RSUX-28 fixed in commit fbeac3c. CreateApplicationUseCase and CreateJobReqUseCase now take only repository + handleGenerator at construction and their business inputs on call() (bible §4.4); the unused required outputDir param on CreateApplicationUseCase.call() and the five unused cargo fields on CreateJobReqUseCase are gone. Added test/create_usecases_test.dart (4 tests). CHANGELOG.md Fixed bullet added. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 55 passed; dart format --output=none --set-exit-if-changed lib test bin -> 70 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Moved the domain cargo (applicant, jobReq, resume, coverLetter, feedback) off the CreateApplicationUseCase and CreateJobReqUseCase constructors onto call(), dropped the unused outputDir param and the five unread fields on CreateJobReqUseCase (bible §4.4). Added test/create_usecases_test.dart. Gate green: analyze clean, 55 tests pass, format 0 changed.
<!-- SECTION:FINAL_SUMMARY:END -->
