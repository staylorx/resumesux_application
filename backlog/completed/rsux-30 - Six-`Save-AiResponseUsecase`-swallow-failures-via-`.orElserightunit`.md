---
id: RSUX-30
title: Six `Save*AiResponseUsecase` swallow failures via `.orElse(right(unit))`
status: Done
assignee: []
created_date: '2026-12-20T00:52:36Z'
updated_date: '2027-01-01T08:50:51Z'
field_updated_at:
  status: '2027-01-01T08:50:51.233Z'
  content: '2027-01-01T08:50:51.233Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/usecases/save_asset_ai_response_usecase.dart
  - lib/src/usecases/save_cover_letter_ai_response_usecase.dart
  - lib/src/usecases/save_feedback_ai_response_usecase.dart
  - lib/src/usecases/save_gig_ai_response_usecase.dart
  - lib/src/usecases/save_job_req_ai_response_usecase.dart
  - lib/src/usecases/save_resume_ai_response_usecase.dart
  - test/save_ai_response_usecases_test.dart
  - CHANGELOG.md
ordinal: 30000
workflow_history:
  - at: '2027-01-01T08:50:51Z'
    author: hermes1-job-card-t_dcb69db2
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Six `Save*AiResponseUsecase` swallow failures via `.orElse(right(unit))`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-30: fixable defect per bible §1.3/§10.15a (declared functional error style: failures travel as Left values, bible §4.6/§4.9), so no DEVIATIONS.md entry. Measured on the tree: exactly six use cases swallowed the repository saveAiResponse Failure via .orElse((_) => TaskEither.right(unit)) — SaveAssetAiResponseUseCase, SaveCoverLetterAiResponseUseCase, SaveFeedbackAiResponseUseCase, SaveGigAiResponseUseCase, SaveJobReqAiResponseUseCase, SaveResumeAiResponseUseCase. Each now returns the repository TaskEither directly; the no-response branch and the three nullable-repository branches still answer Right(unit) as a no-op. Added test/save_ai_response_usecases_test.dart (21 tests: save call + Right, repository failure travels as Left, no-op when no response exists, nullable-repository no-op). The documented intentional save-failure skip in yaml_digest extract_assets/extract_gigs use cases is not one of the six and was left untouched. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 80 passed; dart format --output=none --set-exit-if-changed lib test bin -> 72 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_dcb69db2
created: 2027-01-01T08:50:51Z

---

2027-01-01 (job card-t_dcb69db2): RSUX-30 fixed in commit 8dff720 — the six Save*AiResponseUseCase classes no longer swallow repository failures via .orElse((_) => TaskEither.right(unit)); each returns the repository TaskEither directly so a Failure travels as Left. Added test/save_ai_response_usecases_test.dart (21 tests). CHANGELOG.md Fixed bullet added. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 80 passed; dart format --output=none --set-exit-if-changed lib test bin -> 72 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
The six Save*AiResponseUseCase paths propagate repository save failures as Left values instead of swallowing them via .orElse(right(unit)); no-response / null-repository branches remain Right(unit) no-ops. Added test/save_ai_response_usecases_test.dart (21 tests). Gate green: analyze clean, 80 tests pass, format 0 changed across 72 files.
<!-- SECTION:FINAL_SUMMARY:END -->
