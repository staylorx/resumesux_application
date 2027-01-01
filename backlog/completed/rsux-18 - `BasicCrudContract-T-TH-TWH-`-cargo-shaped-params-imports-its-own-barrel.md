---
id: RSUX-18
title: '`BasicCrudContract<T, TH, TWH>` cargo-shaped params, imports its own barrel'
status: Done
assignee: []
created_date: '2026-12-20T00:52:30Z'
updated_date: '2027-01-01T03:10:49Z'
field_updated_at:
  status: '2027-01-01T03:10:49.946Z'
  content: '2027-01-01T03:10:49.946Z'
labels:
  - deviation
dependencies: []
modified_files:
  - lib/src/repositories/basic_crud_contract.dart
  - DEVIATIONS.md
  - CHANGELOG.md
ordinal: 18000
workflow_history:
  - at: '2027-01-01T03:10:49Z'
    author: hermes1-job-card-t_1681c30f
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`BasicCrudContract<T, TH, TWH>` cargo-shaped params, imports its own barrel
from `src/`, takes `Transaction? txn` not `IUnitOfWork? uow`.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
RSUX-18: three clauses, each triaged per bible §1.3/§10.15a.

1. `Transaction? txn` on the contract (fixed as a fixable defect, no DEVIATIONS entry for this half). `lib/src/repositories/basic_crud_contract.dart` carried an optional `Transaction? txn` on `create`, `deleteAll`, `deleteByHandle` and `update`. Bible §5.5/§10.13 keep repository contracts transaction-free — "no `uow` parameter, no `clearAll`" — the transaction seam sits on the operation (`UnitOfWork`), so the item's `IUnitOfWork? uow` alternative is not the sanctioned shape either. Removed the parameter and the now-unused `transaction.dart` import; the class doc records "Transaction-free: the transaction seam sits on the operation (`UnitOfWork`)". Measured: no use case or test passes `txn`, so no call site changed (landed in a3df281).

2. "imports its own barrel from `src/`" (already fixed, no action). `basic_crud_contract.dart` imports `src/failure.dart` directly and no longer imports `lib/resumesux_application.dart`; the fix landed in `25b3aad` ("test: add dart_arch_test boundary gate; replace barrel imports in lib/src with direct imports") and `test/architecture_test.dart` now pins the front-door rule.

3. "cargo-shaped params" (recorded as a stated deviation, DEVIATIONS.md entry 3). The generic `BasicCrudContract<T, TH, TWH>` base that five contracts implement (`ApplicantRepository`, `ApplicationRepository`, `AssetRepository`, `GigRepository`, `JobReqRepository`) takes the whole entity on `create`/`update` (`{required T item}` / `{required TWH item}`), a bare generic `handle` on `getByHandle`/`deleteByHandle`, and declares a contract-level `deleteAll()`. Bible §4.4/§10.10 ask for discrete business params, §1.5 wants entity-qualified handles, §10.13 keeps contracts wipe-free. It stands because the param is a cohesive domain aggregate (§4.4's own qualifier sends a list outgrowing ~4–5 business inputs to a domain entity; `Applicant` alone declares 10 fields) and one base serves five contracts with the types statically checked; the per-entity redeclaration belongs to the use-case parameter items (RSUX-24, RSUX-28, RSUX-29). Entry landed in af2b1b1.

Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary or store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_1681c30f
created: 2027-01-01T03:10:49Z

---

2026-12-31 (job card-t_1681c30f): RSUX-18 closed over three clauses. (1) `Transaction? txn` removed from `BasicCrudContract.create`/`deleteAll`/`deleteByHandle`/`update` plus its unused import (commit a3df281) — bible §5.5/§10.13 keep contracts transaction-free, so neither `txn` nor `IUnitOfWork? uow` belongs on the contract; no call site passed it. (2) The barrel-import clause was already fixed in `25b3aad` and is pinned by `test/architecture_test.dart`. (3) The generic `BasicCrudContract<T, TH, TWH>` param shape (whole-entity `item`, bare `handle`, contract-level `deleteAll`) recorded as must-live-with in `DEVIATIONS.md` entry 3 (commit af2b1b1) per bible §1.3/§10.15a: §4.4's own qualifier allows a domain entity for an aggregate (`Applicant` has 10 fields), and the per-entity redeclaration belongs to RSUX-24/28/29. `CHANGELOG.md` Unreleased `### Decisions` and `### Fixed` bullets added. Gate: `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 35 passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed. No release channel: pure Dart application-layer package (`publish_to: none`, no binary/store artifact); the deliverable is source on main, read back via `git ls-remote origin refs/heads/main` == HEAD.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`BasicCrudContract` is transaction-free (the optional `Transaction? txn` parameter removed from four methods; barrel-import clause already fixed in `25b3aad`) and the generic entity-typed param shape recorded as DEVIATIONS.md entry 3. Gate green: analyze clean, 35 tests pass, format 0 changed across 62 files.
<!-- SECTION:FINAL_SUMMARY:END -->
