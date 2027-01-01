---
id: RSUX-22
title: '`TaskEither.tryCatch` used inside use cases, not at an adapter boundary'
status: Done
assignee: []
created_date: '2026-12-20T00:52:32Z'
updated_date: '2027-01-01T05:17:24Z'
field_updated_at:
  content: '2027-01-01T05:17:24.881Z'
  status: '2027-01-01T05:17:24.881Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/services/digest_file_reader.dart
  - lib/src/infrastructure/digest_file_reader_impl.dart
  - lib/resumesux_application.dart
  - lib/src/usecases/yaml_digest/extract_applicant_from_digest_usecase.dart
  - lib/src/usecases/yaml_digest/extract_assets_from_digest_usecase.dart
  - lib/src/usecases/yaml_digest/extract_gigs_from_digest_usecase.dart
  - test/digest_file_reader_impl_test.dart
  - test/yaml_digest_extraction_test.dart
  - CHANGELOG.md
ordinal: 22000
workflow_history:
  - at: '2027-01-01T05:17:24Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`TaskEither.tryCatch` used inside use cases, not at an adapter boundary.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-22: fixable defect per bible §1.3/§10.15a, so no DEVIATIONS.md entry. Removed the last TaskEither.tryCatch calls inside use cases: the three yaml_digest extraction use cases wrapped dart:io directory traversal and file reads (Directory, listSync, readAsString, Platform.pathSeparator) in TaskEither.tryCatch. The traversal and reads now live behind a new DigestFileReader service port (lib/src/services/digest_file_reader.dart, exported from the barrel) returning TaskEither<Failure, List<DigestMarkdownFile>>; DigestFileReaderImpl (lib/src/infrastructure/digest_file_reader_impl.dart) holds the TaskEither.tryCatch at the adapter boundary and converts the throwing file-system calls into ServiceFailure values. ExtractApplicantFromDigestUseCase, ExtractAssetsFromDigestUsecase and ExtractGigsFromDigestUsecase inject the reader and compose with flatMap and TaskEither.traverseListSeq; extraction behaviour is unchanged. Measure: grep -rn "tryCatch" lib/src/usecases/ -> 0 hits (only TaskEither.tryCatch/Either.tryCatch inside infrastructure/ and FileRepository/Either contracts remain, at adapter boundaries); dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 0 changed. No release channel: pure Dart application-layer package (publish_to: none, no binary/store artifact); the deliverable is source on main, read back via git ls-remote origin refs/heads/main == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_b7b3dafc
created: 2027-01-01T05:17:23Z

---

2026-12-31 (job card-t_b7b3dafc): RSUX-22 fixed in commit 592e5d5. New DigestFileReader port (lib/src/services/digest_file_reader.dart) + DigestFileReaderImpl (lib/src/infrastructure/digest_file_reader_impl.dart); the three yaml_digest use cases now take the reader and carry no tryCatch or dart:io. Barrel exports the new port; test/digest_file_reader_impl_test.dart (4 tests) and test/yaml_digest_extraction_test.dart (6 tests) added. The same change resolves RSUX-23 (dart:io in use cases) — its card is closed here too. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Removed the last TaskEither.tryCatch calls from use cases (bible §4.5/§4.8): dart:io digest traversal and file reads moved behind a DigestFileReader port whose DigestFileReaderImpl adapter converts the throwing calls to Failure values. Gate green: analyze clean, 50 tests pass, format clean.
<!-- SECTION:FINAL_SUMMARY:END -->
