---
id: RSUX-22
title: '`TaskEither.tryCatch` used inside use cases, not at an adapter boundary'
status: To Do
assignee: []
created_date: '2026-12-20T00:52:32Z'
updated_date: '2027-01-01T04:47:37Z'
field_updated_at:
  content: '2027-01-01T04:47:37.604Z'
labels:
  - deviation
dependencies: []
ordinal: 22000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`TaskEither.tryCatch` used inside use cases, not at an adapter boundary.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-21 note (commit e20c2fd): extract_jobreq_from_file_usecase.dart no longer wraps FileRepository.readFile in TaskEither.tryCatch — it chains readFile(...).toTaskEither().flatMap — so its tryCatch half of this card is already resolved. Remaining TaskEither.tryCatch uses are in the three yaml_digest extraction use cases (around dart:io directory traversal, tracked with RSUX-23).
<!-- SECTION:NOTES:END -->
