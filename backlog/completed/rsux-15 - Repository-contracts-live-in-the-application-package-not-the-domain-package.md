---
id: RSUX-15
title: Repository contracts live in the application package, not the domain package
status: Done
assignee: []
created_date: '2026-12-20T00:52:28Z'
updated_date: '2027-01-01T01:38:52Z'
field_updated_at:
  status: '2027-01-01T01:38:52.875Z'
  content: '2027-01-01T01:38:52.875Z'
labels:
  - deviation
dependencies: []
modified_files:
  - DEVIATIONS.md
  - CHANGELOG.md
ordinal: 15000
workflow_history:
  - at: '2027-01-01T01:38:52Z'
    author: hermes1-job-card-t_a4d27782
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Repository contracts live in the application package, not the domain package.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-15: recorded as a stated and accepted deviation per bible §1.3/§10.15a. DEVIATIONS.md gains entry 2: bible §5.1 (and the §3.1/§3.2 layouts) put repository contracts in `thing_domain`, while every contract here lives under `lib/src/repositories/` and the service ports under `lib/src/services/`. The pinned sibling `resumesux_domain` declares itself pure data with no `Failure` types, and every contract returns `TaskEither<Failure, T>` over this package's sealed `Failure` hierarchy (`lib/src/failure.dart`) — moving the contracts would drag the failure family and the `Transaction`/`UnitOfWork` seam across a repo boundary and bump the pin and consumers for a layout rule with no behavior gain. The `dart_arch_test` boundary gate (`test/architecture_test.dart`) already pins the direction that matters: `repositories/` and `services/` never depend on `usecases/`, production code is cycle-free, the barrel stays closed. No code changed. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 63 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_a4d27782
created: 2027-01-01T01:38:52Z

---

2026-12-31 (job card-t_a4d27782): RSUX-15 recorded as a deliberate deviation per bible §1.3/§10.15a in commit 92ba829. New `DEVIATIONS.md` entry 2: repository and service contracts live in `resumesux_application` (`lib/src/repositories/`, `lib/src/services/`), not in the pinned `resumesux_domain` package (bible §5.1, §3.1), because the domain package declares pure data with no `Failure` types and every contract returns `TaskEither<Failure, T>` over this package's sealed `Failure` hierarchy; the `dart_arch_test` boundary gate pins the layer direction that matters. `CHANGELOG.md` Unreleased `### Decisions` bullet added. No code changed. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 63 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Repository-contracts-in-application-package divergence recorded as accepted deviation (DEVIATIONS.md entry 2, bible §5.1/§3.1) with a CHANGELOG Decisions bullet; no code changed. Gate green: analyze clean, 35 tests pass, format 0 changed across 63 files.
<!-- SECTION:FINAL_SUMMARY:END -->
