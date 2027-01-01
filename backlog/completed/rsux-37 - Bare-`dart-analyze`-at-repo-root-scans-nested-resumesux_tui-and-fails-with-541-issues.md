---
id: RSUX-37
title: >-
  Bare `dart analyze` at repo root scans nested resumesux_tui and fails with 541
  issues
status: Done
assignee: []
created_date: '2026-12-31T16:29:38Z'
updated_date: '2027-01-01T12:26:28Z'
field_updated_at:
  content: '2027-01-01T12:26:28.979Z'
  status: '2027-01-01T12:26:28.979Z'
labels: []
dependencies: []
ordinal: 37000
workflow_history:
  - at: '2026-12-31T16:29:38Z'
    status: To Do
  - at: '2027-01-01T12:26:28Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Pre-existing, surfaced by the RSUX-2 worker and not fixed there (out of scope for a README correction).

Running bare `dart analyze` at the repo root (no path arguments) walks the nested `resumesux_tui/` package as well and exits 3 with `541 issues found` — `override_on_non_overriding_member` and similar warnings from `resumesux_tui/test/` and `resumesux_tui/tool/`. Root `analysis_options.yaml` excludes only `build/**`; `resumesux_tui/` has its own `pubspec.yaml`, `analysis_options.yaml` and `lints` deps, and the root `dart pub get` leaves the nested package's dependencies unresolved, so the root scan resolves nothing inside it.

The nested package itself is clean: `cd resumesux_tui && dart pub get && dart analyze` -> `No issues found!`. The gate invocation `dart analyze --fatal-infos --fatal-warnings lib test bin tool` from the root -> `No issues found!`.

Measured 2026-12-31 at 8e34473.

Fix: either exclude `resumesux_tui/**` from the root `analysis_options.yaml` (and analyze the nested package by its own gate), or have the root gate cover it deliberately after its own `dart pub get`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Bare `dart analyze` at the repo root exits 0 (541 issues / rc=3 measured at 8e34473)
- [x] #2 The nested `resumesux_tui/` package still has a gate of its own — excluded from the root scan, not dropped
- [x] #3 Repo gate green: `dart analyze --fatal-infos --fatal-warnings lib test bin tool` and `dart test` (30 passed at 8e34473)
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-35 (commit 0312c98) made the repo a native pub workspace: root `pubspec.yaml` has `workspace: [resumesux_tui]`, the TUI has `resolution: workspace`, and root melos scripts fan out per package. Measured after: bare `dart analyze` at the repo root exits 0 `No issues found!` (was 541 issues) — AC #1 is satisfied; the nested `resumesux_tui` keeps its own analysis_options and its own gate via `dart run melos run analyze` (per-package exec) and `cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings` -> No issues found! — AC #2 satisfied; repo gate green: melos analyze clean both packages, melos test 96 root + 67 TUI passed — AC #3 satisfied. No code change made for RSUX-37 itself; this card stays open for the feeder to close.

RSUX-37 closed 2027-01-01 as an already-fixed record-only close: the 541-issue defect was resolved by RSUX-35 (0312c98, close 5698e87) — root `pubspec.yaml` declares `workspace: [resumesux_tui]` and the nested package declares `resolution: workspace`. Re-measured on main: bare `dart analyze` at the repo root exits 0 `No issues found!`; root gate `dart analyze --fatal-infos --fatal-warnings lib test bin tool` -> `No issues found!`; the nested `resumesux_tui` keeps its own analysis_options and gate (`cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings` -> `No issues found!`); `dart run melos run analyze` -> both packages `No issues found!`; `dart run melos run test` -> 96 root + 67 TUI passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed (pre-existing format drift outside that path set stays tracked as RSUX-38). No code change.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_50031c6f
created: 2027-01-01T12:26:27Z

---

2027-01-01 (job card-t_50031c6f): RSUX-37 closed as already fixed by RSUX-35 (0312c98, close 5698e87). Proof measured on main: bare `dart analyze` at the repo root exits 0 `No issues found!` (was 541 issues / rc=3 at 8e34473); `dart analyze --fatal-infos --fatal-warnings lib test bin tool` -> `No issues found!`; `cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings` -> `No issues found!`; `dart run melos run analyze` -> both packages `No issues found!`; `dart run melos run test` -> 96 root + 67 TUI passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed. No release channel: `publish_to: none`; source on main is the artifact, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
ALREADY FIXED — verified 2027-01-01, no code change. RSUX-35 (0312c98) declared the native pub workspace with resumesux_tui, so bare `dart analyze` at the repo root now exits 0 (was 541 issues at 8e34473). The nested package keeps its own analysis_options and gate; melos analyze clean in both packages, melos test 96 root + 67 TUI passed, format 0 changed across 75 files. Source on main is the artifact (no release channel).
<!-- SECTION:FINAL_SUMMARY:END -->
