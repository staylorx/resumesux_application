---
id: RSUX-3
title: '`pubspec.yaml` has no `homepage`/`repository` — `dart pub publish --dry-run`'
status: Done
assignee: []
created_date: '2026-12-20T00:52:22Z'
updated_date: '2026-12-31T16:51:18Z'
field_updated_at:
  content: '2026-12-31T16:51:17.711Z'
  status: '2026-12-31T16:51:18.582Z'
labels: []
dependencies: []
ordinal: 3000
workflow_history:
  - at: '2026-12-31T16:51:15Z'
    checked: {ac: [1, 2]}
  - at: '2026-12-31T16:51:18Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`pubspec.yaml` has no `homepage`/`repository` — `dart pub publish --dry-run`
warns.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 pubspec.yaml declares a repository (or homepage) URL — dart pub publish --dry-run no longer emits the homepage/repository warning
- [x] #2 Repo gate green: dart analyze --fatal-infos --fatal-warnings lib test bin tool and dart test
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-3: `pubspec.yaml` lacked a `homepage`/`repository` field, so `dart pub publish --dry-run` warned "It's strongly recommended to include a homepage or repository field". Added `repository: https://github.com/staylorx/resumesux_application` directly after `version`, matching the estate convention (`bpmn_application`, `circuit_planner_core`, `id_*`). The warning is gone; the dry-run's two remaining warnings are unchanged and separate — the first-party `resumesux_domain` git dependency (private package, `publish_to: none`, tracked by RSUX-4) and the plural `docs/` directory (filed as RSUX-39). No code changed.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_31b96acc
created: 2026-12-31T16:51:16Z

---

2026-12-31 (job card-t_31b96acc): `pubspec.yaml` +1 line (`repository: https://github.com/staylorx/resumesux_application`), code commit 1a439bc. `dart pub publish --dry-run` at 1a439bc lists 2 warnings (first-party git-source dependency; plural `docs/` directory) — the homepage/repository warning is gone. Gate: `dart analyze --fatal-infos --fatal-warnings lib test bin tool` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed (`tool/clean_deep.dart` drift pre-existing, RSUX-38).

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`pubspec.yaml` now declares `repository: https://github.com/staylorx/resumesux_application`; `dart pub publish --dry-run` no longer warns about a missing homepage/repository field. Gate green: analyze clean, 30 tests pass, format clean on lib/test/bin.
<!-- SECTION:FINAL_SUMMARY:END -->
