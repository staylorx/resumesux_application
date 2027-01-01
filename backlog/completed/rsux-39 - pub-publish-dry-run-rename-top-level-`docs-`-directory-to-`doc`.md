---
id: RSUX-39
title: 'pub publish --dry-run: rename top-level `docs/` directory to `doc`'
status: Done
assignee: []
created_date: '2026-12-31T16:51:18Z'
updated_date: '2027-01-01T13:33:18Z'
field_updated_at:
  status: '2027-01-01T13:33:18.490Z'
  content: '2027-01-01T13:33:18.490Z'
labels: []
dependencies: []
modified_files:
  - CHANGELOG.md
  - DEVIATIONS.md
  - resumesux_tui/README.md
  - doc/tui-design-spec.md
  - doc/tui-evidence/README.md
  - doc/tui-evidence/applicants_wireframe.txt
  - doc/tui-gap-analysis.md
type: chore
ordinal: 39000
workflow_history:
  - at: '2026-12-31T16:51:19Z'
    status: To Do
  - at: '2027-01-01T13:33:18Z'
    author: hermes1-job-card-t_94dafb16
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`dart pub publish --dry-run` warns: "Rename the top-level \"docs\" directory to \"doc\"." Measured 2026-12-31 at 1a439bc: the repo has a tracked top-level `docs/` (`docs/tui-design-spec.md`, `docs/tui-evidence/`, `docs/tui-gap-analysis.md`) and no `doc/`; the warning is the last packaging warning alongside the first-party `resumesux_domain` git-source one (seen while landing RSUX-3).

Fix: `git mv docs doc` and refresh every pointer to the repo's own `docs/` directory — `docs/tui-design-spec.md:14` (sibling link), `resumesux_tui/README.md:89`. (Hits in `AGENTS.md:5` and `test/dependency_license_test.dart` name the external bible clone's `docs/`, not this repo's — leave them.) No code change.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-39: `git mv docs doc` moved the tracked top-level directory (`doc/tui-design-spec.md`, `doc/tui-evidence/README.md`, `doc/tui-evidence/applicants_wireframe.txt`, `doc/tui-gap-analysis.md`, all 4 recorded as renames in code commit dfcbbc8) and refreshed every pointer to this repo's own docs dir: `doc/tui-design-spec.md` sibling link to `doc/tui-gap-analysis.md`, `resumesux_tui/README.md` link to `doc/tui-design-spec.md`, and `DEVIATIONS.md` entry 5 revisit trigger. External-bible mentions (`AGENTS.md:5`, `test/dependency_license_test.dart:14,18`) and the Dart source path `src/repositories/docs/` were left alone. `dart pub publish --dry-run` now reports 1 warning (the first-party `resumesux_domain` git-source dependency, RSUX-4); the "Rename the top-level docs directory to doc" warning is gone. No code change.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_94dafb16
created: 2027-01-01T13:33:18Z

---

2027-01-01 (job card-t_94dafb16): RSUX-39 fixed in commit dfcbbc8 — `git mv docs doc` (4 tracked files, 100% renames) plus pointer updates in `doc/tui-design-spec.md`, `resumesux_tui/README.md`, `DEVIATIONS.md`, and a `CHANGELOG.md` Unreleased Changed bullet. `dart pub publish --dry-run` on the clean tree: 2 warnings -> 1 warning (only the `resumesux_domain` git-source one, RSUX-4, remains). Gate: `dart run melos run analyze` -> both packages No issues found!; `dart run melos run test` -> 96 root + 67 TUI passed; `dart format --output=none --set-exit-if-changed lib test bin tool` -> 79 files, 0 changed; `dart format --output=none --set-exit-if-changed resumesux_tui` -> 30 files, 0 changed. No release channel: `publish_to: none`, pure Dart application-layer package (no app entrypoint/binary artifact); source on main is the artifact, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
FIXED — top-level `docs/` renamed to `doc/` (`git mv`, dfcbbc8) and every pointer to the repo's own docs dir refreshed (`doc/tui-design-spec.md`, `resumesux_tui/README.md`, `DEVIATIONS.md`, CHANGELOG bullet). `dart pub publish --dry-run` warnings 2 -> 1; only the first-party `resumesux_domain` git-source dependency (RSUX-4) remains. Gate green: melos analyze both packages clean, melos test 96 root + 67 TUI passed, dart format 0 changed (79 + 30 files). No release channel (`publish_to: none`); source on main is the artifact.
<!-- SECTION:FINAL_SUMMARY:END -->
