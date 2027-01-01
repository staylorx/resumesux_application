---
id: RSUX-33
title: '`GetJobReqUsecase` re-reads the file it just processed, discarding a value'
status: Done
assignee: []
created_date: '2026-12-20T00:52:38Z'
updated_date: '2027-01-01T10:30:21Z'
field_updated_at:
  content: '2027-01-01T10:30:21.967Z'
  status: '2027-01-01T10:30:21.967Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/get_job_req_usecase.dart
  - test/get_job_req_usecase_test.dart
  - CHANGELOG.md
ordinal: 33000
workflow_history:
  - at: '2027-01-01T10:30:21Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`GetJobReqUsecase` re-reads the file it just processed, discarding a value
mid-chain.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-33: `GetJobReqUseCase.call()` read the job-requirement file, and on a `ParsingFailure` from `jobReqRepository.createJobReqFromContent` delegated to `ExtractJobReqFromFileUseCase` (which reads the file, calls the AI, persists the job requirement and returns a `JobReqWithHandle`) — then mapped that result to `unit`, discarding the `JobReqWithHandle`, re-read the file and called `createJobReqFromContent` a second time. The fallback's `TaskEither<Failure, JobReqWithHandle>` is now returned directly: this use case reads the file once, asks the repository to create the job requirement once, and returns the extractor's value. Added `test/get_job_req_usecase_test.dart` (5 tests: parse success returns the parsed `JobReqWithHandle` with the extractor untouched; `ParsingFailure` returns the extractor value with one `readFile` and one `createJobReqFromContent` call; a non-parsing failure propagates as `Left`; a read failure propagates with nothing else run; composing `call()` leaves the repository untouched until `run()`). Fixable defect per bible §1.3/§10.15a, so no new `DEVIATIONS.md` entry.

Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 96 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_25f3b34c
created: 2027-01-01T10:30:20Z

---

2027-01-01 (job card-t_25f3b34c): RSUX-33 fixed in commit 80538b0. `lib/src/usecases/get_job_req_usecase.dart` returns the extractor's `JobReqWithHandle` directly instead of mapping it to `unit`, re-reading the file and calling `createJobReqFromContent` again; added `test/get_job_req_usecase_test.dart` (5 tests); `CHANGELOG.md` Unreleased -> Fixed bullet added (fixable defect, no new `DEVIATIONS.md` entry). Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 96 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed. No release channel: `publish_to: none`; source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
GetJobReqUseCase returns the ExtractJobReqFromFileUseCase's JobReqWithHandle directly when createJobReqFromContent fails with a ParsingFailure, instead of discarding it and re-reading the file to create the job requirement a second time. 5 new tests. Gate green: analyze clean, 96 tests pass, format 0 changed across 75 files; source on main is the shipped artifact (no release channel).
<!-- SECTION:FINAL_SUMMARY:END -->
