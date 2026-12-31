---
id: RSUX-7
title: 'No `analysis_options` gate for `public_member_api_docs` / `todo: error`'
status: Done
assignee: []
created_date: '2026-12-20T00:52:24Z'
updated_date: '2026-12-31T18:57:17Z'
field_updated_at:
  content: '2026-12-31T18:57:17.025Z'
  status: '2026-12-31T18:57:17.822Z'
labels: []
dependencies: []
ordinal: 7000
workflow_history:
  - at: '2026-12-31T18:57:17Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
No `analysis_options` gate for `public_member_api_docs` / `todo: error`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-7: stale premise — fixed before the board conversion. The audit snapshot it came from was at d4c1026 (2026-02-23), where `analysis_options.yaml` had `# todo: ignore` and no `public_member_api_docs` rule. Commit 339f9b4 (2026-10-08, "chore: tighten analysis_options strict block; document public API; move stray TODOs to BACKLOG") mapped `todo: error` at analysis_options.yaml:19 and enabled `public_member_api_docs: true` at analysis_options.yaml:44. Verified on HEAD that both rules bite: a probe file carrying `// TODO:` and an undocumented public function fails the gate with `error - TODO ... - todo` and `info - Missing documentation for a public member ... - public_member_api_docs` (rc=3); probe deleted. Current tree: `dart analyze --fatal-infos --fatal-warnings` -> No issues found! (also clean scoped to `lib test bin tool`); `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed (`tool/clean_deep.dart` drift is pre-existing RSUX-38). The nested `resumesux_tui/` package (added 2026-10-11, after the audit) has its own analysis_options without these two rules — enabling public_member_api_docs there reports 366 infos — filed as RSUX-40, not folded into this close. No code changed; CHANGELOG.md Unreleased bullet records the measurement.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_fe883cfb
created: 2026-12-31T18:57:16Z

---

2026-12-31 (job card-t_fe883cfb): RSUX-7 closed as already fixed; no code changed. Root `analysis_options.yaml` carries `todo: error` (:19) and `public_member_api_docs: true` (:44) since 339f9b4 (2026-10-08); the audit snapshot at d4c1026 predates it. Probe proved both rules bite (`error ... - todo`, `info ... - public_member_api_docs`, rc=3). Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed. Follow-up RSUX-40 filed for the nested `resumesux_tui/analysis_options.yaml`, which lacks both rules (366 infos measured). CHANGELOG.md Unreleased bullet added; card moved to backlog/completed/. No release channel: pure Dart application-layer package with no app entrypoint / binary artifact (source on main is the deliverable).

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Stale premise — already fixed. The audit snapshot behind the item (d4c1026, 2026-02-23) predates commit 339f9b4 (2026-10-08), which mapped `todo: error` (analysis_options.yaml:19) and enabled `public_member_api_docs: true` (analysis_options.yaml:44). Both rules verified live on HEAD by a probe (rc=3 with `todo` error and `public_member_api_docs` info). Gate green: analyze clean, 30 tests pass, format 0 changed on lib/test/bin. No code changed; CHANGELOG.md Unreleased records the measurement, and the nested resumesux_tui gap is filed as RSUX-40.
<!-- SECTION:FINAL_SUMMARY:END -->
