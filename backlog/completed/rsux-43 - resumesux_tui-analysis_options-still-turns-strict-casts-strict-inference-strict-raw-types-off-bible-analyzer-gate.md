---
id: RSUX-43
title: >-
  resumesux_tui analysis_options still turns strict-casts / strict-inference /
  strict-raw-types off (bible analyzer gate)
status: Done
assignee: []
created_date: '2027-01-01T14:06:23Z'
updated_date: '2027-01-01T15:03:41Z'
field_updated_at:
  status: '2027-01-01T15:03:41.675Z'
  content: '2027-01-01T15:03:41.675Z'
labels: []
dependencies: []
modified_files:
  - resumesux_tui/analysis_options.yaml
  - resumesux_tui/lib/src/widgets/table.dart
  - resumesux_tui/lib/src/widgets/detail.dart
  - CHANGELOG.md
type: chore
ordinal: 43000
workflow_history:
  - at: '2027-01-01T14:06:24Z'
    status: To Do
  - at: '2027-01-01T15:03:41Z'
    author: hermes1-job-card-t_82803d32
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`resumesux_tui/analysis_options.yaml` still turns the strict analyzer flags OFF: `strict-casts: false`, `strict-inference: false`, `strict-raw-types: false`, plus the lint rule `strict_top_level_inference: false` — while the root `analysis_options.yaml` (RSUX-9) carries all three strict flags on and no such override. So the TUI package's gate does not enforce the strict block the bible's analyzer gate names.

Measured 2027-01-01 on resumesux_tui after RSUX-40 (773d1ac, `public_member_api_docs` + `todo: error` green): setting the three strict flags to true and running `dart analyze --fatal-infos --fatal-warnings` -> `50 issues found`, rc=3: 14 `error` diagnostics (8 `argument_type_not_assignable` where implicit `dynamic` flows into a typed parameter, 2 `non_bool_condition`, 4 `non_bool_operand`) in `lib/src/widgets/table.dart` (:135, :152, :161, :183, :187-188, :253) and `lib/src/widgets/detail.dart` (:188, :192-193), plus 36 `inference_failure_on_untyped_parameter` warnings on the untyped private helpers of those two files. Dropping the `strict_top_level_inference: false` override as well adds 40 `strict_top_level_inference` diagnostics -> 90 total. Annotating that code is a code change, so it was filed rather than folded into RSUX-40.

Fix: turn `strict-casts` / `strict-inference` / `strict-raw-types` on in `resumesux_tui/analysis_options.yaml`, drop the `strict_top_level_inference: false` linter override, annotate the flagged helpers/params, and keep the TUI gate green under its own `dart analyze --fatal-infos --fatal-warnings`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 resumesux_tui/analysis_options.yaml sets strict-casts, strict-inference and strict-raw-types true and drops the strict_top_level_inference: false override
- [x] #2 cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings exits 0 (50 issues measured with the strict flags alone, 90 with the linter rule too)
- [x] #3 root gate stays green: dart analyze --fatal-infos --fatal-warnings -> No issues found! and dart test -> 96 passed
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-43: fixed. `resumesux_tui/analysis_options.yaml` now sets `strict-casts`, `strict-inference` and `strict-raw-types` true and drops the `strict_top_level_inference: false` lint override (commit d7a9475), matching the root gate (RSUX-9).

Measured after the flip: 90 diagnostics — 14 errors (8 `argument_type_not_assignable`, 2 `non_bool_condition`, 4 `non_bool_operand`), 36 `inference_failure_on_untyped_parameter` warnings, 40 `strict_top_level_inference` infos — all on the untyped private helper parameters of `lib/src/widgets/table.dart` (69) and `lib/src/widgets/detail.dart` (21). Those parameters are now explicitly typed (`ScreenBuffer`, `Theme`, `int`, `List<int>`, `Rect`); no behavior changed.

Gate: `dart run melos run analyze` -> SUCCESS (both packages No issues found!); `dart run melos run test` -> SUCCESS (97 resumesux_application + 67 resumesux_tui passed); `dart format --output=none --set-exit-if-changed .` -> 0 changed. No `DEVIATIONS.md` entry (fixable defect, bible §1.3/§10.15a). No release channel: `publish_to: none`, no app or binary artifact — source on `origin/main` is the deliverable.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_82803d32
created: 2027-01-01T15:03:41Z

---

2027-01-01 (job card-t_82803d32): RSUX-43 fixed in commit d7a9475. `resumesux_tui/analysis_options.yaml` sets `strict-casts` / `strict-inference` / `strict-raw-types` true and drops the `strict_top_level_inference: false` override; the 90 diagnostics they flagged (14 errors, 36 untyped-parameter warnings, 40 strict_top_level_inference infos) all sat on untyped private helper parameters in `table.dart` and `detail.dart`, now explicitly typed with no behavior change. Gate: `dart run melos run analyze` -> SUCCESS; `dart run melos run test` -> 97 application + 67 tui passed; `dart format --output=none --set-exit-if-changed .` -> 0 changed. No release channel: `publish_to: none`, no app/binary artifact — source on `origin/main` is the deliverable, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`resumesux_tui/analysis_options.yaml` now sets strict-casts, strict-inference and strict-raw-types true and drops the `strict_top_level_inference: false` lint override (d7a9475); the 90 diagnostics they flagged were all untyped private helper parameters in `table.dart` and `detail.dart`, now explicitly typed with no behavior change. Gate green: melos analyze SUCCESS, melos test SUCCESS (97 application + 67 tui), format 0 changed. No release channel (`publish_to: none`) — `origin/main` is the artifact.
<!-- SECTION:FINAL_SUMMARY:END -->
