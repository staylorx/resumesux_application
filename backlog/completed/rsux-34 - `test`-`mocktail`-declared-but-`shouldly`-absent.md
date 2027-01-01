---
id: RSUX-34
title: '`test`/`mocktail` declared but `shouldly` absent'
status: Done
assignee: []
created_date: '2026-12-20T00:52:38Z'
updated_date: '2027-01-01T10:56:08Z'
field_updated_at:
  content: '2027-01-01T10:56:08.112Z'
  status: '2027-01-01T10:56:08.112Z'
labels:
  - deviation
dependencies: []
ordinal: 34000
workflow_history:
  - at: '2027-01-01T10:56:08Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`test`/`mocktail` declared but `shouldly` absent.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-34: STALE PREMISE — the item came from the retired BACKLOG.md (18481ce, 2026-09-24), which recorded that `test`/`mocktail` were declared but `shouldly` was absent and the package had no tests. By the time the item was converted to the board the premise was already false: `shouldly: ^0.5.0+1 # MIT` is declared in `pubspec.yaml` dev_dependencies (added in 6727ac0, 2026-11-25, deps: label every pubspec dependency with its SPDX license + add the gate, bible §14) and resolved in the committed `pubspec.lock`. Measured 2027-01-01: 13 of the 18 `test/*.dart` suites import `package:shouldly/shouldly.dart`, 7 suites import `package:mocktail/mocktail.dart` (mocks at the use-case seam only). Same class as RSUX-1/6/10 closed in 43d8dfb. No code change; closed Done as a record-only stale-premise close.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_6ef27a54
created: 2027-01-01T10:56:07Z

---

2027-01-01 (job card-t_6ef27a54): RSUX-34 closed as stale premise. Proof: `git show 18481ce:BACKLOG.md` carried the claim; `shouldly` added in 6727ac0; current tree `pubspec.yaml:27` declares `shouldly: ^0.5.0+1`, `pubspec.lock:381` resolves it, 13/18 `test/*.dart` suites import shouldly and 7 import mocktail. Gate on the tree: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 96 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed. No release channel: `publish_to: none`; source on main is the artifact, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
STALE — verified 2027-01-01, no code change. `shouldly` is declared (`pubspec.yaml` dev_dependencies `shouldly: ^0.5.0+1`, added in 6727ac0) and resolved in `pubspec.lock`; 13 of 18 `test/*.dart` suites import it and 7 import `mocktail`. The claim came from the retired BACKLOG.md (18481ce) and was already false when converted (same class as RSUX-1/6/10, 43d8dfb). Gate green: analyze clean, 96 tests pass, format 0 changed across 75 files. Source on main is the artifact (no release channel).
<!-- SECTION:FINAL_SUMMARY:END -->
