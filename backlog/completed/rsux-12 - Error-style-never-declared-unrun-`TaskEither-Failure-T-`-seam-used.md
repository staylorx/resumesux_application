---
id: RSUX-12
title: 'Error style never declared: unrun `TaskEither<Failure, T>` seam used'
status: Done
assignee: []
created_date: '2026-12-20T00:52:27Z'
updated_date: '2026-12-31T23:04:02Z'
field_updated_at:
  status: '2026-12-31T23:04:02.299Z'
  content: '2026-12-31T23:04:02.299Z'
labels:
  - deviation
dependencies: []
modified_files:
  - README.md
  - DEVIATIONS.md
  - CHANGELOG.md
ordinal: 12000
workflow_history:
  - at: '2026-12-31T23:04:02Z'
    author: hermes1-job-card-t_a0108903
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Error style never declared: unrun `TaskEither<Failure, T>` seam used
everywhere without declaration.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-12: error style declared in every home the bible names (bible 4.9/10.20). The barrel doc comment declares it in commit ac91823 (RSUX-11); this close adds the README `## Error style` section near the top quoting the barrel declaration verbatim (FP-style tuples, unrun `TaskEither<Failure, T>`, `.run()` for `Future<Either<Failure, T>>`) and new `DEVIATIONS.md` entry 1 recording the unrun-TaskEither seam as a stated and accepted departure from the `Future<Either<...>>` default (4.6/4.9): every repository contract and use case presents the unrun `TaskEither`, and the CLI/TUI consumers `.run()` at their own boundary. `AGENTS.md` already declares the error style; its one-line pointer to `DEVIATIONS.md` is a pending human paste (protected instruction file) — exact block in the Comment. No code changed. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_a0108903
created: 2026-12-31T23:04:02Z

---

2026-12-31 (job card-t_a0108903): RSUX-12 fixed in commit 147a52c. README gains the `## Error style` declaration near the top (barrel doc is the authority, landed in ac91823 / RSUX-11); new `DEVIATIONS.md` entry 1 records the unrun `TaskEither<Failure, T>` seam as a stated and accepted departure from the `Future<Either<...>>` default (bible 4.6/4.9/10.20). No code changed. Pending human paste — AGENTS.md is a protected instruction file and cannot be written unattended: add one line under Layer & wiring: "Deliberate doctrine deviations live in [`DEVIATIONS.md`](DEVIATIONS.md) — that file is the record, and this one only points at it." Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Error style declared in the README (barrel already declared in ac91823) plus DEVIATIONS.md entry 1 recording the unrun-TaskEither seam as a declared departure from the `Future<Either<...>>` default (bible 4.9/10.20); no code change. Gate green: analyze clean, 30 tests pass, format 0 changed across 62 files. Pending: one-line AGENTS.md pointer to DEVIATIONS.md (protected file; paste block in comment).
<!-- SECTION:FINAL_SUMMARY:END -->
