---
id: RSUX-40
title: >-
  `resumesux_tui/analysis_options.yaml` lacks `public_member_api_docs` / `todo:
  error`
status: Done
assignee: []
created_date: '2026-12-31T18:57:10Z'
updated_date: '2027-01-01T14:06:50Z'
field_updated_at:
  status: '2027-01-01T14:06:49.619Z'
  content: '2027-01-01T14:06:50.531Z'
labels: []
dependencies: []
modified_files:
  - resumesux_tui/analysis_options.yaml
  - resumesux_tui/lib/src/app/store.dart
  - resumesux_tui/lib/src/app/shell.dart
  - resumesux_tui/lib/src/data/demo_data.dart
  - resumesux_tui/lib/src/input/key_model.dart
  - resumesux_tui/lib/src/input/mouse.dart
  - resumesux_tui/lib/src/term/ansi.dart
  - resumesux_tui/lib/src/term/screen_buffer.dart
  - resumesux_tui/lib/src/term/terminal.dart
  - resumesux_tui/lib/src/term/theme.dart
  - resumesux_tui/lib/src/widgets/detail.dart
  - resumesux_tui/lib/src/widgets/frame.dart
  - resumesux_tui/lib/src/widgets/header.dart
  - resumesux_tui/lib/src/widgets/help.dart
  - resumesux_tui/lib/src/widgets/modal.dart
  - resumesux_tui/lib/src/widgets/palette.dart
  - resumesux_tui/lib/src/widgets/rect.dart
  - resumesux_tui/lib/src/widgets/status_bar.dart
  - resumesux_tui/lib/src/widgets/table.dart
  - CHANGELOG.md
type: chore
ordinal: 40000
workflow_history:
  - at: '2026-12-31T18:57:11Z'
    status: To Do
  - at: '2027-01-01T14:06:49Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The nested `resumesux_tui/` package (added 2026-10-11 in 7dbbff2, after the audit snapshot behind RSUX-7) carries its own `resumesux_tui/analysis_options.yaml` that includes `package:lints/recommended.yaml` but sets neither `public_member_api_docs` nor `analyzer.errors.todo: error`; it also turns strict-casts/inference/raw-types off. So the gate RSUX-7 asked for is live in the root package but absent from the TUI package.

Measured 2026-12-31 at 742dbc1 on `resumesux_tui`: `grep -rn TODO lib bin tool test` -> 0 hits; adding `todo: error` and `public_member_api_docs: true` to its analysis_options and running `dart analyze --fatal-infos --fatal-warnings` -> `366 issues found` (all `public_member_api_docs` infos, e.g. `lib/src/widgets/table.dart:16`), rc=2; without them `dart analyze --fatal-infos --fatal-warnings` -> `No issues found!`.

Fix: add `public_member_api_docs: true` and `todo: error` to `resumesux_tui/analysis_options.yaml`, document the 366 public members it then flags (the tui is a k9s-style UI package; docs belong on its public API), and keep the nested gate green under its own `dart pub get` + `dart analyze --fatal-infos --fatal-warnings`. Root `dart analyze` does not reach the package (see RSUX-37), so the nested gate is the only one it gets.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 resumesux_tui/analysis_options.yaml enables public_member_api_docs and maps todo: error
- [x] #2 cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings exits 0 (366 infos measured at 742dbc1)
- [x] #3 root gate stays green: dart analyze --fatal-infos --fatal-warnings -> No issues found! and dart test -> 30 passed
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-40: fixed. `resumesux_tui/analysis_options.yaml` now maps `todo: error` under `analyzer.errors` and enables `public_member_api_docs` under `linter.rules` (commit 773d1ac), matching the root package's gate (RSUX-9). The lint then flagged 365 public members (the item measured 366 at 742dbc1) across 18 `resumesux_tui/lib/src/` files — store, shell, demo_data, key_model, mouse, ansi, screen_buffer, terminal, theme, detail, frame, header, help, modal, palette, rect, status_bar, table — all documented with `///` doc comments, and the six single-line enums (`LoadState`, `Sorting`, `PaneFocus`, `FocusMode`, `StatusLevel`, `MouseButton`) expanded so each value carries its own doc.

Probe: a throwaway file in `resumesux_tui/lib/src/` carrying `// TODO:` and an undocumented public function made the nested gate report `error ... - todo` + `info ... - public_member_api_docs`, rc=2; probe deleted.

Gate: `cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings` -> No issues found!; root `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 96 passed (the item's 30 predates the newer use-case suites); `cd resumesux_tui && dart test` -> 67 passed; `dart format --output=none --set-exit-if-changed .` -> 0 changed.

The package's `strict-casts` / `strict-inference` / `strict-raw-types` stay off — annotating that code is a separate change, filed as RSUX-43 (50 diagnostics, 14 of them errors, measured with the three flags on). No `DEVIATIONS.md` entry (fixable defect, bible §1.3/§10.15a). No release channel: `publish_to: none`, no app or binary artifact — source on `origin/main` is the deliverable.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_3859e3e2
created: 2027-01-01T14:06:45Z

---

2027-01-01 (job card-t_3859e3e2): RSUX-40 fixed in commit 773d1ac. `resumesux_tui/analysis_options.yaml` adds `todo: error` and `public_member_api_docs: true`; 365 public members documented with `///` across 18 `resumesux_tui/lib/src/` files; six single-line enums expanded for per-value docs. Probe proved both rules bite (rc=2). Gate: TUI analyze -> No issues found!; root analyze -> No issues found!; `dart test` -> 96 root + 67 TUI passed; `dart format --output=none --set-exit-if-changed .` -> 0 changed. Follow-up RSUX-43 filed for the nested package's strict-flag block (50 diagnostics, 14 errors measured with the three flags on). No release channel: `publish_to: none`, no app/binary artifact — source on `origin/main` is the deliverable, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`resumesux_tui/analysis_options.yaml` now maps `todo: error` and enables `public_member_api_docs` (773d1ac); the 365 public members it flagged across `resumesux_tui/lib/src/` are documented and six single-line enums expanded for per-value docs. Gate green: TUI analyze clean, root analyze clean, 96 root + 67 TUI tests pass, format 0 changed. Nested strict flags remain off and are filed as RSUX-43.
<!-- SECTION:FINAL_SUMMARY:END -->
