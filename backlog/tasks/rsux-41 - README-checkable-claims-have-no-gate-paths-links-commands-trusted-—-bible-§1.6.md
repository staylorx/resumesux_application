---
id: RSUX-41
title: >-
  README checkable claims have no gate (paths, links, commands trusted — bible
  §1.6)
status: To Do
assignee: []
created_date: '2027-01-01T00:03:17Z'
labels: []
dependencies: []
ordinal: 41000
workflow_history:
  - at: '2027-01-01T00:03:18Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`README.md` names files, links and commands (`test/architecture_test.dart`, `test/dependency_license_test.dart`, `tool/fitness/run_fitness.dart`, `config.yaml`, `.env.example`, `DEVIATIONS.md`, `AGENTS.md`, `dart run bin/resumesux.dart --help`), and nothing in `test/` reads the README, so a rename or flag change goes stale silently. Bible §1.6/§9.12 requires a README gate test resolving each checkable claim against the filesystem / pubspec `name:`. The false symbols RSUX-13 removed by hand are what this gate would catch.
<!-- SECTION:DESCRIPTION:END -->
