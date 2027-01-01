---
id: RSUX-36
title: Two lib/ comments still cite the retired BACKLOG.md (a dangling reference)
status: Done
assignee: []
created_date: '2026-12-20T00:55:37Z'
updated_date: '2027-01-01T11:56:25Z'
field_updated_at:
  content: '2027-01-01T11:56:25.609Z'
  status: '2027-01-01T11:56:25.609Z'
labels: []
dependencies: []
modified_files:
  - lib/src/repositories/business/job_req_repository.dart
  - lib/src/services/database_service.dart
  - CHANGELOG.md
ordinal: 36000
workflow_history:
  - at: '2027-01-01T11:56:25Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Two comments in `lib/` still name the retired file as the queue:

- `lib/src/repositories/business/job_req_repository.dart:24`
- `lib/src/services/database_service.dart:2`

`BACKLOG.md` was deleted when this repo adopted the `backlog/` board (2026-12-20), so both are dangling references to a file that no longer exists. Repoint each at the board — one line of prose per site, no behaviour change.

Found by the conversion's whole-tree sweep, which could not touch `lib/` (the conversion was scoped to `backlog/`, the root file, CHANGELOG and doc pointers).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-36: both `lib/` comments repointed from the retired `BACKLOG.md` to the `backlog/` board — `lib/src/repositories/business/job_req_repository.dart` (the file-system-path coupling note on `createJobReqFromContent`) and `lib/src/services/database_service.dart` (the `DatabaseService` placement note). Comment-only change, no behaviour change; a dangling doc reference is a fixable defect per bible §1.3/§10.15a, so no `DEVIATIONS.md` entry.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_19d35f94
created: 2027-01-01T11:56:24Z

---

2027-01-01 (job card-t_19d35f94): RSUX-36 fixed. Both dangling `BACKLOG.md` comments now cite the `backlog/` board: `lib/src/repositories/business/job_req_repository.dart:24` and `lib/src/services/database_service.dart:2`. `git grep -n BACKLOG -- lib/` -> 0 hits. CHANGELOG.md Unreleased -> Fixed bullet added. Gate: `dart run melos run analyze` -> both packages No issues found!; `dart run melos run test` -> 96 root + 67 TUI passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 75 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`); source on main is the artifact, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Two lib/ comments repointed from retired BACKLOG.md to the backlog/ board (job_req_repository.dart and database_service.dart); comment-only, no behaviour change. Gate green: analyze clean on both packages, 96 root + 67 TUI tests pass, format 0 changed across 75 files. Source on main is the artifact (no release channel, publish_to: none).
<!-- SECTION:FINAL_SUMMARY:END -->
