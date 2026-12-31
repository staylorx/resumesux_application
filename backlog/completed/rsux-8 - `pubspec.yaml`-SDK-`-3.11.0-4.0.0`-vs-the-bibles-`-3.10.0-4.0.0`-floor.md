---
id: RSUX-8
title: '`pubspec.yaml` SDK `>=3.11.0 <4.0.0` vs the bible''s `>=3.10.0 <4.0.0` floor'
status: Done
assignee: []
created_date: '2026-12-20T00:52:25Z'
updated_date: '2026-12-31T19:57:17Z'
field_updated_at:
  status: '2026-12-31T19:57:17.316Z'
  labels: '2026-12-31T19:57:17.316Z'
  content: '2026-12-31T19:57:17.316Z'
labels: []
dependencies: []
modified_files:
  - pubspec.yaml
  - resumesux_tui/pubspec.yaml
  - CHANGELOG.md
ordinal: 8000
workflow_history:
  - at: '2026-12-31T19:57:17Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`pubspec.yaml` SDK `>=3.11.0 <4.0.0` vs the bible's `>=3.10.0 <4.0.0` floor.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-8: current doctrine is >=3.12.0 <4.0.0 baseline, and an SDK constraint is a floor, never a pin (§2 Toolchain; §1.3/§10.15a): a raised floor is not a deviation and lowering one to match a doc is forbidden. The item quoted the bible's retired >=3.10.0 floor. Repo floor was >=3.11.0 — below today's baseline — so both pubspec.yaml files were raised to >=3.12.0 <4.0.0 (root and nested resumesux_tui). Gate on Dart 3.13.1: root dart pub get ok, dart analyze --fatal-infos --fatal-warnings -> No issues found!, dart test -> 30 passed, dart format --output=none --set-exit-if-changed lib test bin -> 0 changed; resumesux_tui dart pub get ok, analyze -> No issues found!, dart test -> 67 passed, format drift 19/27 files is pre-existing RSUX-38. CHANGELOG.md Unreleased Changed bullet added. No release channel: package publish_to: none, no binary artifact.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_645161ca
created: 2026-12-31T19:57:17Z

---

2026-12-31 (job card-t_645161ca): RSUX-8 closed by aligning both pubspec SDK floors to the current bible baseline >=3.12.0 <4.0.0 (was >=3.11.0; the card's >=3.10.0 reference is the bible's retired floor). Per §2 an SDK floor is a floor not a pin, a raised floor is not a deviation, and it is never lowered to match the doc. Gate green: root analyze clean, 30 tests, format 0 changed on lib/test/bin; tui analyze clean, 67 tests (tui format drift pre-existing RSUX-38). CHANGELOG updated; card moved to backlog/completed/.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Raised the SDK floor in pubspec.yaml and resumesux_tui/pubspec.yaml from >=3.11.0 <4.0.0 to the current bible baseline >=3.12.0 <4.0.0 (RSUX-8). Doctrine check: the item quoted the retired >=3.10.0 floor and treated the higher floor as a deviation; current §2 makes the SDK constraint a floor, never a pin, with a raised floor not a deviation (§1.3/§10.15a). Gate green on Dart 3.13.1: root analyze clean, 30 tests passed, format 0 changed; tui analyze clean, 67 tests passed.
<!-- SECTION:FINAL_SUMMARY:END -->
