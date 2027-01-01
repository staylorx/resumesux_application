---
id: RSUX-23
title: '`dart:io` used directly in application-layer use cases (`Directory`,'
status: Done
assignee: []
created_date: '2026-12-20T00:52:32Z'
updated_date: '2027-01-01T05:17:31Z'
field_updated_at:
  content: '2027-01-01T05:17:31.104Z'
  status: '2027-01-01T05:17:31.104Z'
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
ordinal: 23000
workflow_history:
  - at: '2027-01-01T05:17:31Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`dart:io` used directly in application-layer use cases (`Directory`,
`listSync`, `readAsString`, `Platform.pathSeparator`).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-23: fixable defect per bible §1.3/§10.15a, so no DEVIATIONS.md entry. Resolved by the same change as RSUX-22 (commit 592e5d5): the dart:io directory traversal and file reads (Directory, listSync, readAsString, Platform.pathSeparator) that ExtractApplicantFromDigestUseCase, ExtractAssetsFromDigestUsecase and ExtractGigsFromDigestUsecase performed directly now live behind the DigestFileReader service port (lib/src/services/digest_file_reader.dart) and its DigestFileReaderImpl adapter (lib/src/infrastructure/digest_file_reader_impl.dart). The use cases take DigestMarkdownFile values (path, slash-separated relativePath, content) and no longer import dart:io. Measure: grep -rn "dart:io" lib/src/usecases/ -> 0 hits; dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_b7b3dafc
created: 2027-01-01T05:17:29Z

---

2026-12-31 (job card-t_b7b3dafc): RSUX-23 resolved in commit 592e5d5, the same change that closed RSUX-22. dart:io Directory/listSync/readAsString and Platform.pathSeparator moved out of the three yaml_digest use cases behind the DigestFileReader port + DigestFileReaderImpl adapter. Gate: dart run melos run analyze -> No issues found!; dart run melos run test -> 50 passed; dart format --output=none --set-exit-if-changed lib test bin -> 0 changed. No release channel: pure Dart application-layer package (publish_to: none); source on main is the artifact.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
dart:io directory traversal and file reads removed from the application-layer use cases behind a DigestFileReader port and DigestFileReaderImpl adapter. Gate green: analyze clean, 50 tests pass, format clean.
<!-- SECTION:FINAL_SUMMARY:END -->
