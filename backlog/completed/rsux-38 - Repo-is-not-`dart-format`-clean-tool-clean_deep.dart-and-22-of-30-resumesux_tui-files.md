---
id: RSUX-38
title: >-
  Repo is not `dart format` clean: tool/clean_deep.dart and 22 of 30
  resumesux_tui files
status: Done
assignee: []
created_date: '2026-12-31T16:29:40Z'
updated_date: '2027-01-01T12:57:12Z'
field_updated_at:
  status: '2027-01-01T12:57:08.270Z'
  content: '2027-01-01T12:57:12.679Z'
labels: []
dependencies: []
modified_files:
  - tool/clean_deep.dart
  - resumesux_tui/bin/resumesux_tui.dart
  - resumesux_tui/lib/src/app/shell.dart
  - resumesux_tui/lib/src/app/store.dart
  - resumesux_tui/lib/src/data/demo_data.dart
  - resumesux_tui/lib/src/input/key_model.dart
  - resumesux_tui/lib/src/input/keymap.dart
  - resumesux_tui/lib/src/input/mouse.dart
  - resumesux_tui/lib/src/term/screen_buffer.dart
  - resumesux_tui/lib/src/term/terminal.dart
  - resumesux_tui/lib/src/term/theme.dart
  - resumesux_tui/lib/src/widgets/detail.dart
  - resumesux_tui/lib/src/widgets/help.dart
  - resumesux_tui/lib/src/widgets/modal.dart
  - resumesux_tui/lib/src/widgets/status_bar.dart
  - resumesux_tui/lib/src/widgets/table.dart
  - resumesux_tui/test/input_decoder_test.dart
  - resumesux_tui/test/interaction_test.dart
  - resumesux_tui/test/renderer_test.dart
  - resumesux_tui/test/resize_test.dart
  - resumesux_tui/tool/clean_deep.dart
  - resumesux_tui/tool/dump_layout.dart
  - resumesux_tui/tool/smoke_test.dart
  - CHANGELOG.md
ordinal: 38000
workflow_history:
  - at: '2026-12-31T16:29:41Z'
    status: To Do
  - at: '2027-01-01T12:57:08Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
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
- [x] #1 `dart format --output=none --set-exit-if-changed lib test bin tool` exits 0 from the root
- [x] #2 `dart format --output=none --set-exit-if-changed resumesux_tui` exits 0
- [x] #3 No behavior change: formatting only, repo gate `dart analyze --fatal-infos --fatal-warnings lib test bin tool` + `dart test` still green
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Reformatted with `dart format`: `tool/clean_deep.dart` in the root package and the 22 of 30 `resumesux_tui/` Dart files that failed `--set-exit-if-changed`. The tall-style formatter wrapped three single-line `if (...) return ...;` sites in `resumesux_tui/` (`lib/src/app/store.dart`, `test/resize_test.dart`, `tool/smoke_test.dart`), which tripped `curly_braces_in_flow_control_structures`; braces were added there — no behaviour change. Fixable defect per bible §1.3/§10.15a, so no `DEVIATIONS.md` entry.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_4958219a
created: 2027-01-01T12:57:11Z

---

2027-01-01 (job card-t_4958219a): RSUX-38 landed as format-only commit 94bfeaf (root `tool/clean_deep.dart` + 22 `resumesux_tui/` files, plus braces at the 3 `curly_braces_in_flow_control_structures` sites the formatter wrap created). Gate: `dart format --output=none --set-exit-if-changed lib test bin tool` -> 79 files, 0 changed, rc=0; `dart format --output=none --set-exit-if-changed resumesux_tui` -> 30 files, 0 changed, rc=0; `dart run melos run analyze` -> both packages No issues found!; `dart analyze --fatal-infos --fatal-warnings lib test bin tool` -> No issues found!; `dart run melos run test` -> 96 root + 67 TUI passed. No release channel: `publish_to: none`; source on main is the artifact, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
FIXED — repo is `dart format` clean. Formatted `tool/clean_deep.dart` and the 22 drifted `resumesux_tui/` files (commit 94bfeaf), plus braces at three wrapped one-line `if` sites so analyze stays green. Both format invocations exit 0; melos analyze clean in both packages; 96 root + 67 TUI tests passed. No behaviour change; no release channel (source on main is the artifact).
<!-- SECTION:FINAL_SUMMARY:END -->
