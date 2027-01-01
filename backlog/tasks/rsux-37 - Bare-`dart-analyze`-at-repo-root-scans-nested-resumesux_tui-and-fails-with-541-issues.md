---
id: RSUX-37
title: >-
  Bare `dart analyze` at repo root scans nested resumesux_tui and fails with 541
  issues
status: To Do
assignee: []
created_date: '2026-12-31T16:29:38Z'
updated_date: '2027-01-01T11:31:34Z'
field_updated_at:
  content: '2027-01-01T11:31:34.437Z'
labels: []
dependencies: []
ordinal: 37000
workflow_history:
  - at: '2026-12-31T16:29:38Z'
    status: To Do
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
- [ ] #1 Bare `dart analyze` at the repo root exits 0 (541 issues / rc=3 measured at 8e34473)
- [ ] #2 The nested `resumesux_tui/` package still has a gate of its own — excluded from the root scan, not dropped
- [ ] #3 Repo gate green: `dart analyze --fatal-infos --fatal-warnings lib test bin tool` and `dart test` (30 passed at 8e34473)
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-35 (commit 0312c98) made the repo a native pub workspace: root `pubspec.yaml` has `workspace: [resumesux_tui]`, the TUI has `resolution: workspace`, and root melos scripts fan out per package. Measured after: bare `dart analyze` at the repo root exits 0 `No issues found!` (was 541 issues) — AC #1 is satisfied; the nested `resumesux_tui` keeps its own analysis_options and its own gate via `dart run melos run analyze` (per-package exec) and `cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings` -> No issues found! — AC #2 satisfied; repo gate green: melos analyze clean both packages, melos test 96 root + 67 TUI passed — AC #3 satisfied. No code change made for RSUX-37 itself; this card stays open for the feeder to close.
<!-- SECTION:NOTES:END -->
