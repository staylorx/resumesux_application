---
id: RSUX-5
title: Two `TODO` comments sit in `lib/`; `todo` is mapped to `error`
status: Done
assignee: []
created_date: '2026-12-20T00:52:23Z'
updated_date: '2026-12-31T17:50:02Z'
field_updated_at:
  content: '2026-12-31T17:50:01.704Z'
  status: '2026-12-31T17:50:02.481Z'
labels: []
dependencies: []
ordinal: 5000
workflow_history:
  - at: '2026-12-31T17:50:02Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Two `TODO` comments sit in `lib/`; `todo` is mapped to `error`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-5: stale premise — fixed before the board conversion. `git log -S TODO -- lib/` names 339f9b4 (2026-10-08, "chore: tighten analysis_options strict block; document public API; move stray TODOs to BACKLOG"), which rewrote the two TODO comments the item cited: `lib/src/repositories/business/job_req_repository.dart:24` ("// TODO: far too coupled to the file system…") became a plain comment citing BACKLOG, and `lib/src/services/database_service.dart:2` ("// TODO: move out to a different package…") became a doc comment citing BACKLOG. Measured on HEAD: `git grep -c TODO HEAD -- lib/` -> 0 files (only the RSUX-5 task file itself contains the word TODO), `todo: error` is still mapped at `analysis_options.yaml:19`. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed. No code changed; the two comments' remaining BACKLOG references are RSUX-36's scope. Recorded in CHANGELOG.md Unreleased.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_13afa1bc
created: 2026-12-31T17:50:00Z

---

2026-12-31 (job card-t_13afa1bc): RSUX-5 closed as already fixed; no code changed. TODO comments removed by 339f9b4 (2026-10-08); `git grep -c TODO HEAD -- lib/` -> 0 files; `todo: error` mapped at analysis_options.yaml:19. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed. CHANGELOG.md Unreleased bullet added; card moved to backlog/completed/. No release channel: pure Dart application-layer package with no app entrypoint / binary artifact (source on main is the deliverable).

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Stale premise — already fixed. Both TODO comments in lib/ were rewritten out by commit 339f9b4 (2026-10-08); current state: 0 TODO matches in lib/, `todo: error` still mapped in analysis_options.yaml:19. Gate green: analyze clean, 30 tests pass, format 0 changed. No code changed; CHANGELOG.md Unreleased records the measurement and the fixing commit.
<!-- SECTION:FINAL_SUMMARY:END -->
