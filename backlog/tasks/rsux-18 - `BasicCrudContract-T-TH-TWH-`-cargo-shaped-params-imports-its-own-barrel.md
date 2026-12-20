---
id: RSUX-18
title: '`BasicCrudContract<T, TH, TWH>` cargo-shaped params, imports its own barrel'
status: To Do
assignee: []
created_date: '2026-12-20T00:52:30Z'
labels:
  - deviation
dependencies: []
ordinal: 18000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`BasicCrudContract<T, TH, TWH>` cargo-shaped params, imports its own barrel
from `src/`, takes `Transaction? txn` not `IUnitOfWork? uow`.
<!-- SECTION:DESCRIPTION:END -->
