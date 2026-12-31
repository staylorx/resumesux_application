---
id: RSUX-2
title: >-
  README names use-case and repository-contract tests that do not exist (the
  suite itself does)
status: Done
assignee: []
created_date: '2026-12-20T00:52:22Z'
updated_date: '2026-12-31T16:26:47Z'
field_updated_at:
  content: '2026-12-31T16:26:47.593Z'
  status: '2026-12-31T16:26:47.593Z'
labels: []
dependencies: []
ordinal: 2000
workflow_history:
  - at: '2026-12-31T16:26:47Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`README.md`'s Testing section (line 54) says: "Run tests with `dart test`. The test suite includes unit tests for use cases and repository contracts."

MEASURED 2026-12-20, and the original premise is now stale: a suite DOES exist — six files under `test/` (architecture_test, config_repository_impl_test, dependency_license_test, fitness_scorer_test, grade_scorer_test, http_ai_service_test) plus `test/fixtures/` and `test/support/`. What does not exist is the second sentence's claim: there are no use-case tests and no repository-contract suite, so the README overstates what a reader will find. The card arrived from the retired BACKLOG.md saying no suite existed at all; that half has since landed (6727ac0).

Fix either way: write the use-case and repository-contract tests the sentence names, or correct the sentence to describe the suite that is actually there.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 README.md's Testing section describes the suite that actually exists, or the named use-case and repository-contract tests exist
- [x] #2 `ls test/*.dart` and the README sentence agree on what runs
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-2: README.md's Testing section claimed unit tests for use cases and repository contracts. The suite that exists is six files — architecture_test.dart (dart_arch_test boundary gate), config_repository_impl_test.dart, dependency_license_test.dart, fitness_scorer_test.dart, grade_scorer_test.dart, http_ai_service_test.dart — and `dart test` reports 30 passing tests. Corrected the Testing sentence to name that real coverage and state that use-case and repository-contract tests do not exist yet. No test code added.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_cf8ab7c3
created: 2026-12-31T16:26:45Z

---

2026-12-31: README.md Testing section corrected (`ls test/*.dart` = 6 files matching the description). Gate: `dart analyze --fatal-infos --fatal-warnings lib test bin tool` → No issues found!; `dart test` → 30 passed. Pre-existing, unrelated: root `dart analyze` also scans sibling resumesux_tui/ and reports 541 diagnostics for its own unresolved package, and `dart format` flags tool/clean_deep.dart.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
README.md's Testing section no longer claims use-case and repository-contract tests; it names the six test files and their real coverage (architecture boundary gate, config repository, HTTP AI service, fitness/grade scorers, dependency-licence gate) and states use-case and repository-contract tests do not exist yet. `dart test` passes 30 tests.
<!-- SECTION:FINAL_SUMMARY:END -->
