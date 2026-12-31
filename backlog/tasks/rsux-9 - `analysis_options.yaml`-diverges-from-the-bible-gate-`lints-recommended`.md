---
id: RSUX-9
title: '`analysis_options.yaml` diverges from the bible gate: `lints/recommended`'
status: To Do
assignee: []
created_date: '2026-12-20T00:52:25Z'
updated_date: '2026-12-31T18:57:25Z'
field_updated_at:
  content: '2026-12-31T18:57:25.141Z'
labels:
  - deviation
dependencies: []
ordinal: 9000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`analysis_options.yaml` diverges from the bible gate: `lints/recommended`
base, no `public_member_api_docs`, `todo` not `error`, `invalid_assignment:
warning`, and `prefer_const_constructors` both enabled and ignored.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Two of the clauses this card lists are stale: the root `analysis_options.yaml` has carried `public_member_api_docs: true` (:44) and `todo: error` (:19) since commit 339f9b4 (2026-10-08); the audit snapshot behind the card was d4c1026 (2026-02-23), where `todo` was commented out and the doc lint absent (closed on RSUX-7, job card-t_fe883cfb). The remaining divergence against the bible gate still stands: `lints/recommended` base instead of the bible's rule set, `invalid_assignment: warning` (:20), and `prefer_const_constructors` enabled under `linter.rules` (:43) while its diagnostic is `ignore` under `analyzer.errors` (:23). Recorded 2026-12-31.
<!-- SECTION:NOTES:END -->
