---
id: RSUX-40
title: >-
  `resumesux_tui/analysis_options.yaml` lacks `public_member_api_docs` / `todo:
  error`
status: To Do
assignee: []
created_date: '2026-12-31T18:57:10Z'
labels: []
dependencies: []
type: chore
ordinal: 40000
workflow_history:
  - at: '2026-12-31T18:57:11Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The nested `resumesux_tui/` package (added 2026-10-11 in 7dbbff2, after the audit snapshot behind RSUX-7) carries its own `resumesux_tui/analysis_options.yaml` that includes `package:lints/recommended.yaml` but sets neither `public_member_api_docs` nor `analyzer.errors.todo: error`; it also turns strict-casts/inference/raw-types off. So the gate RSUX-7 asked for is live in the root package but absent from the TUI package.

Measured 2026-12-31 at 742dbc1 on `resumesux_tui`: `grep -rn TODO lib bin tool test` -> 0 hits; adding `todo: error` and `public_member_api_docs: true` to its analysis_options and running `dart analyze --fatal-infos --fatal-warnings` -> `366 issues found` (all `public_member_api_docs` infos, e.g. `lib/src/widgets/table.dart:16`), rc=2; without them `dart analyze --fatal-infos --fatal-warnings` -> `No issues found!`.

Fix: add `public_member_api_docs: true` and `todo: error` to `resumesux_tui/analysis_options.yaml`, document the 366 public members it then flags (the tui is a k9s-style UI package; docs belong on its public API), and keep the nested gate green under its own `dart pub get` + `dart analyze --fatal-infos --fatal-warnings`. Root `dart analyze` does not reach the package (see RSUX-37), so the nested gate is the only one it gets.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 resumesux_tui/analysis_options.yaml enables public_member_api_docs and maps todo: error
- [ ] #2 cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings exits 0 (366 infos measured at 742dbc1)
- [ ] #3 root gate stays green: dart analyze --fatal-infos --fatal-warnings -> No issues found! and dart test -> 30 passed
<!-- AC:END -->
