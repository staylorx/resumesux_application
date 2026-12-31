---
id: RSUX-39
title: 'pub publish --dry-run: rename top-level `docs/` directory to `doc`'
status: To Do
assignee: []
created_date: '2026-12-31T16:51:18Z'
labels: []
dependencies: []
type: chore
ordinal: 39000
workflow_history:
  - at: '2026-12-31T16:51:19Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`dart pub publish --dry-run` warns: "Rename the top-level \"docs\" directory to \"doc\"." Measured 2026-12-31 at 1a439bc: the repo has a tracked top-level `docs/` (`docs/tui-design-spec.md`, `docs/tui-evidence/`, `docs/tui-gap-analysis.md`) and no `doc/`; the warning is the last packaging warning alongside the first-party `resumesux_domain` git-source one (seen while landing RSUX-3).

Fix: `git mv docs doc` and refresh every pointer to the repo's own `docs/` directory — `docs/tui-design-spec.md:14` (sibling link), `resumesux_tui/README.md:89`. (Hits in `AGENTS.md:5` and `test/dependency_license_test.dart` name the external bible clone's `docs/`, not this repo's — leave them.) No code change.
<!-- SECTION:DESCRIPTION:END -->
