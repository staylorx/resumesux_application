---
id: RSUX-2
title: >-
  README names use-case and repository-contract tests that do not exist (the
  suite itself does)
status: To Do
assignee: []
created_date: '2026-12-20T00:52:22Z'
updated_date: '2026-12-20T00:55:37Z'
labels: []
dependencies: []
ordinal: 2000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`README.md`'s Testing section (line 54) says: "Run tests with `dart test`. The test suite includes unit tests for use cases and repository contracts."

MEASURED 2026-12-20, and the original premise is now stale: a suite DOES exist — six files under `test/` (architecture_test, config_repository_impl_test, dependency_license_test, fitness_scorer_test, grade_scorer_test, http_ai_service_test) plus `test/fixtures/` and `test/support/`. What does not exist is the second sentence's claim: there are no use-case tests and no repository-contract suite, so the README overstates what a reader will find. The card arrived from the retired BACKLOG.md saying no suite existed at all; that half has since landed (6727ac0).

Fix either way: write the use-case and repository-contract tests the sentence names, or correct the sentence to describe the suite that is actually there.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 README.md's Testing section describes the suite that actually exists, or the named use-case and repository-contract tests exist
- [ ] #2 `ls test/*.dart` and the README sentence agree on what runs
<!-- AC:END -->
