---
id: RSUX-27
title: '`Usecase` / `UseCase` naming is inconsistent across the package'
status: Done
assignee: []
created_date: '2026-12-20T00:52:34Z'
updated_date: '2027-01-01T07:21:24Z'
field_updated_at:
  status: '2027-01-01T07:21:24.697Z'
  content: '2027-01-01T07:21:24.697Z'
labels:
  - deviation
dependencies: []
modified_files:
  - CHANGELOG.md
  - docs/tui-gap-analysis.md
  - test/naming_test.dart
ordinal: 27000
workflow_history:
  - at: '2027-01-01T07:21:24Z'
    author: hermes1-job-card-t_c8263196
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`Usecase` / `UseCase` naming is inconsistent across the package.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-27: fixable defect per bible §1.3/§10.15a (naming), so no DEVIATIONS.md entry. Standardized the use-case suffix on `UseCase` (bible §1.4/§2: every use case is `*UseCase`): renamed the 22 classes spelled `*Usecase` (GetApplicantUseCase, GetJobReqUseCase, GenerateApplicationUseCase, GenerateCoverLetterUseCase, GenerateFeedbackUseCase, GenerateResumeUseCase, GetAllApplicantsUseCase, GetConfigUseCase, GetDefaultProviderUseCase, RemoveApplicantUseCase, RemoveJobReqUseCase, SaveAssetAiResponseUseCase, SaveCoverLetterAiResponseUseCase, SaveFeedbackAiResponseUseCase, SaveGigAiResponseUseCase, SaveJobReqAiResponseUseCase, SaveResumeAiResponseUseCase, UpdateApplicantUseCase, UpdateJobReqUseCase, ExtractJobReqFromFileUseCase, ExtractAssetsFromDigestUseCase, ExtractGigsFromDigestUseCase) plus their camelCase fields (generateResumeUseCase, createJobReqUseCase, ...) and the test helper locals; the 4 classes already spelled `UseCase` (CreateApplicationUseCase, CreateJobReqUseCase, GetApplicationUseCase, ExtractApplicantFromDigestUseCase) unchanged. Zero call sites in bin/ or resumesux_tui/; snake_case files stay `_usecase.dart`. Added test/naming_test.dart (guard: lib/ must not contain `Usecase`). Measure: identifiers in lib/ spelling `Usecase` -> 24 files / 123 occurrences before, 0 after; `UseCase` spelled classes 4 of 26 before, 26 of 26 after. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 51 passed; dart format --output=none --set-exit-if-changed lib test bin -> 69 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_c8263196
created: 2027-01-01T07:21:24Z

---

2027-01-01 (job card-t_c8263196): RSUX-27 fixed in commit f735b51. Standardized all 22 `*Usecase` classes to `*UseCase` (matching the 4 already spelled `UseCase` and the bible examples), swept the camelCase fields and test helpers, added test/naming_test.dart as the ratchet, updated docs/tui-gap-analysis.md, CHANGELOG.md Fixed bullet added. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 51 passed; dart format --output=none --set-exit-if-changed lib test bin -> 69 files, 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->
