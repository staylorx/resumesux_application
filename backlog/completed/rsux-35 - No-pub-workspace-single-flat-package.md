---
id: RSUX-35
title: No pub workspace / single flat package
status: Done
assignee: []
created_date: '2026-12-20T00:52:39Z'
updated_date: '2027-01-01T11:31:33Z'
field_updated_at:
  status: '2027-01-01T11:31:33.517Z'
  content: '2027-01-01T11:31:33.518Z'
labels:
  - deviation
dependencies: []
modified_files:
  - pubspec.yaml
  - resumesux_tui/pubspec.yaml
  - CHANGELOG.md
ordinal: 35000
workflow_history:
  - at: '2027-01-01T11:31:33Z'
    author: hermes1-job-card-t_6948d35e
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
No pub workspace / single flat package.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-35: FIXED — the repo is a native pub workspace. Root `pubspec.yaml` declares `workspace: [resumesux_tui]` and `resumesux_tui/pubspec.yaml` declares `resolution: workspace` (commit 0312c98), so one `dart pub get` and one lockfile cover both packages. Root `melos:` scripts fan out per package (`exec.command` for `analyze`, `test` with `packageFilters.dirExists: test`, `clean:deep`); the TUI's duplicate `melos:` block and `melos` dev dependency are removed so the root block is the single script contract. Measured after: `dart run melos run analyze` -> both packages `No issues found!`; `dart run melos run test` -> 96 root + 67 TUI passed; bare `dart analyze` at the repo root exits 0. The item's other clauses (contracts + use cases + services + failures in one application package; no adapter package) were already recorded in `DEVIATIONS.md` entries 2 and 4 and did not change. Fixable toolchain defect per bible §1.3/§10.15a, so no new deviation entry.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_6948d35e
created: 2027-01-01T11:31:33Z

---

2027-01-01 (job card-t_6948d35e): RSUX-35 fixed in commit 0312c98. Touched `pubspec.yaml`, `resumesux_tui/pubspec.yaml`, `CHANGELOG.md`. Gate: `dart run melos run analyze` -> both packages `No issues found!`; `dart run melos run test` -> 96 root + 67 TUI passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed. Bare `dart analyze` at the repo root now exits 0 (was 541 issues — satisfies RSUX-37 AC #1). No release channel: `publish_to: none`, pure-Dart application package; source on main is the artifact, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
FIXED — repo is now a native pub workspace: root `pubspec.yaml` declares `workspace: [resumesux_tui]`, the TUI declares `resolution: workspace`, root melos scripts fan out per package, and the TUI's duplicate melos block/dep is gone. Gate green: melos analyze clean on both packages, melos test 96 root + 67 TUI passed, format 75 files 0 changed; bare `dart analyze` at root exits 0. Other single-flat-package clauses remain recorded in DEVIATIONS.md entries 2 and 4. No release channel (`publish_to: none`); source on main is the artifact.
<!-- SECTION:FINAL_SUMMARY:END -->
