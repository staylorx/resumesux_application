---
id: RSUX-43
title: >-
  resumesux_tui analysis_options still turns strict-casts / strict-inference /
  strict-raw-types off (bible analyzer gate)
status: To Do
assignee: []
created_date: '2027-01-01T14:06:23Z'
labels: []
dependencies: []
type: chore
ordinal: 43000
workflow_history:
  - at: '2027-01-01T14:06:24Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`resumesux_tui/analysis_options.yaml` still turns the strict analyzer flags OFF: `strict-casts: false`, `strict-inference: false`, `strict-raw-types: false`, plus the lint rule `strict_top_level_inference: false` — while the root `analysis_options.yaml` (RSUX-9) carries all three strict flags on and no such override. So the TUI package's gate does not enforce the strict block the bible's analyzer gate names.

Measured 2027-01-01 on resumesux_tui after RSUX-40 (773d1ac, `public_member_api_docs` + `todo: error` green): setting the three strict flags to true and running `dart analyze --fatal-infos --fatal-warnings` -> `50 issues found`, rc=3: 14 `error` diagnostics (8 `argument_type_not_assignable` where implicit `dynamic` flows into a typed parameter, 2 `non_bool_condition`, 4 `non_bool_operand`) in `lib/src/widgets/table.dart` (:135, :152, :161, :183, :187-188, :253) and `lib/src/widgets/detail.dart` (:188, :192-193), plus 36 `inference_failure_on_untyped_parameter` warnings on the untyped private helpers of those two files. Dropping the `strict_top_level_inference: false` override as well adds 40 `strict_top_level_inference` diagnostics -> 90 total. Annotating that code is a code change, so it was filed rather than folded into RSUX-40.

Fix: turn `strict-casts` / `strict-inference` / `strict-raw-types` on in `resumesux_tui/analysis_options.yaml`, drop the `strict_top_level_inference: false` linter override, annotate the flagged helpers/params, and keep the TUI gate green under its own `dart analyze --fatal-infos --fatal-warnings`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 resumesux_tui/analysis_options.yaml sets strict-casts, strict-inference and strict-raw-types true and drops the strict_top_level_inference: false override
- [ ] #2 cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings exits 0 (50 issues measured with the strict flags alone, 90 with the linter rule too)
- [ ] #3 root gate stays green: dart analyze --fatal-infos --fatal-warnings -> No issues found! and dart test -> 96 passed
<!-- AC:END -->
