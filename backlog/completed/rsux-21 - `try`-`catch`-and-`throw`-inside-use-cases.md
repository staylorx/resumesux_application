---
id: RSUX-21
title: '`try`/`catch` and `throw` inside use cases'
status: Done
assignee: []
created_date: '2026-12-20T00:52:31Z'
updated_date: '2027-01-01T04:47:36Z'
field_updated_at:
  content: '2027-01-01T04:47:36.735Z'
  status: '2027-01-01T04:47:36.735Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/services/json_response_parser.dart
  - lib/src/infrastructure/json_response_parser_impl.dart
  - lib/resumesux_application.dart
  - lib/src/usecases/extract_jobreq_from_file_usecase.dart
  - lib/src/usecases/yaml_digest/extract_applicant_from_digest_usecase.dart
  - lib/src/usecases/yaml_digest/extract_assets_from_digest_usecase.dart
  - lib/src/usecases/yaml_digest/extract_gigs_from_digest_usecase.dart
  - test/json_response_parser_impl_test.dart
  - CHANGELOG.md
ordinal: 21000
workflow_history:
  - at: '2027-01-01T04:47:36Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`try`/`catch` and `throw` inside use cases.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-21: fixable defect per bible §1.3/§10.15a, so no DEVIATIONS.md entry. Removed every hand-rolled try/catch and throw from lib/src/usecases/: the four extraction use cases decoded AI response JSON with local try/catch, and two threw a repository Failure from inside TaskEither.tryCatch. JSON object extraction now lives behind the JsonResponseParser service port (lib/src/services/json_response_parser.dart), implemented by JsonResponseParserImpl (lib/src/infrastructure/json_response_parser_impl.dart) at the adapter boundary: Either.tryCatch wraps dart:convert's jsonDecode and answers ParsingFailure values (bible §4.5, §4.8). ExtractJobReqFromFileUsecase, ExtractApplicantFromDigestUseCase, ExtractAssetsFromDigestUsecase and ExtractGigsFromDigestUsecase take the parser as a required constructor dependency. ExtractJobReqFromFileUsecase chains FileRepository.readFile's Either with flatMap and no longer wraps the read in TaskEither.tryCatch; ExtractApplicantFromDigestUseCase.call composes extraction and applicantRepository.create with flatMap so a save failure stays a Left value instead of being thrown and caught back. Added test/json_response_parser_impl_test.dart (3 tests). Measure: grep -rnE '\b(throw|try|catch)\b' lib/src/usecases/ -> 0 hits; dart analyze --fatal-infos --fatal-warnings lib test bin tool -> No issues found!; dart test -> 40 passed; dart format --output=none --set-exit-if-changed on the changed files -> 0 changed (root tool/clean_deep.dart drift is pre-existing RSUX-38). No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_517b699f
created: 2027-01-01T04:47:35Z

---

2026-12-31 (job card-t_517b699f): RSUX-21 fixed in commit e20c2fd. New JsonResponseParser port (lib/src/services/json_response_parser.dart) + JsonResponseParserImpl (lib/src/infrastructure/json_response_parser_impl.dart); the four extraction use cases now take the parser and no longer contain hand-rolled try/catch or throw. ExtractJobReqFromFileUsecase uses FileRepository.readFile(...).toTaskEither().flatMap and ExtractApplicantFromDigestUseCase.call returns save failures as Left values. Barrel exports the new port; test/json_response_parser_impl_test.dart added (3 tests). Sibling note added to RSUX-22 for the removed readFile tryCatch. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 40 passed; dart format --output=none --set-exit-if-changed on changed files -> 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Removed all hand-rolled try/catch and throw from use cases (bible §4.8/§4.5): AI response JSON parsing moved to a JsonResponseParser port + adapter-boundary impl; four extraction use cases inject the parser and compose Either values without throwing. Gate green: analyze clean, 40 tests pass, changed files format-clean.
<!-- SECTION:FINAL_SUMMARY:END -->
