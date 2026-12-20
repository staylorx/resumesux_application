---
id: RSUX-36
title: Two lib/ comments still cite the retired BACKLOG.md (a dangling reference)
status: To Do
assignee: []
created_date: '2026-12-20T00:55:37Z'
labels: []
dependencies: []
ordinal: 36000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Two comments in `lib/` still name the retired file as the queue:

- `lib/src/repositories/business/job_req_repository.dart:24`
- `lib/src/services/database_service.dart:2`

`BACKLOG.md` was deleted when this repo adopted the `backlog/` board (2026-12-20), so both are dangling references to a file that no longer exists. Repoint each at the board — one line of prose per site, no behaviour change.

Found by the conversion's whole-tree sweep, which could not touch `lib/` (the conversion was scoped to `backlog/`, the root file, CHANGELOG and doc pointers).
<!-- SECTION:DESCRIPTION:END -->
