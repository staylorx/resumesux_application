---
id: RSUX-1
title: No `test/` directory — `dart test` exits 65; zero tests ship despite
status: Done
assignee: []
created_date: '2026-12-20T00:52:21Z'
updated_date: '2026-12-20T00:55:23Z'
labels: []
dependencies: []
ordinal: 1000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
No `test/` directory — `dart test` exits 65; zero tests ship despite
`test:`/`mocktail:` in `dev_dependencies`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 test/ exists and ships suites (6 files at 2026-12-20), verified by `ls test/*.dart`
- [x] #2 pubspec dev_dependencies declare test, mocktail, shouldly and dart_arch_test — verified in pubspec.yaml
<!-- AC:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
STALE — verified 2026-12-20, not carried over as work. test/ exists with six suites (architecture_test.dart, config_repository_impl_test.dart, dependency_license_test.dart, fitness_scorer_test.dart, grade_scorer_test.dart, http_ai_service_test.dart) and dev_dependencies carry test ^1.28.0, mocktail ^1.0.4, shouldly ^0.5.0+1 and dart_arch_test ^0.3.1. The gate arrived in 6727ac0 (deps: label every pubspec dependency with its SPDX license + add the gate, bible §14). This item came from the retired BACKLOG.md, whose own preamble claimed everything in it was open — it was not.
<!-- SECTION:FINAL_SUMMARY:END -->
