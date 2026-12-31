---
id: RSUX-38
title: >-
  Repo is not `dart format` clean: tool/clean_deep.dart and 22 of 30
  resumesux_tui files
status: To Do
assignee: []
created_date: '2026-12-31T16:29:40Z'
labels: []
dependencies: []
ordinal: 38000
workflow_history:
  - at: '2026-12-31T16:29:41Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Pre-existing, surfaced by the RSUX-2 worker and not fixed there (out of scope for a README correction).

The repo is not `dart format` clean at 8e34473:

- Root package: `dart format --output=none --set-exit-if-changed lib test bin tool` -> `Changed tool/clean_deep.dart` (66 files, 1 changed), rc=1.
- Nested `resumesux_tui/`: `dart format --output=none --set-exit-if-changed resumesux_tui` -> `22 changed` of 30 dart files, rc=1.

The repo's working agreement names "everything formatted" as part of green, so both halves fail on files nobody is editing.

Fix: run `dart format` over the root package and `resumesux_tui/` as its own commit (no code change expected beyond formatting), then confirm both invocations exit 0.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `dart format --output=none --set-exit-if-changed lib test bin tool` exits 0 from the root
- [ ] #2 `dart format --output=none --set-exit-if-changed resumesux_tui` exits 0
- [ ] #3 No behavior change: formatting only, repo gate `dart analyze --fatal-infos --fatal-warnings lib test bin tool` + `dart test` still green
<!-- AC:END -->
