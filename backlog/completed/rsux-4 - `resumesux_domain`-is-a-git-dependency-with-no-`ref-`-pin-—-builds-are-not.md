---
id: RSUX-4
title: '`resumesux_domain` is a git dependency with no `ref:` pin — builds are not'
status: Done
assignee: []
created_date: '2026-12-20T00:52:22Z'
updated_date: '2026-12-31T17:21:06Z'
field_updated_at:
  status: '2026-12-31T17:21:06.039Z'
  content: '2026-12-31T17:21:06.039Z'
labels: []
dependencies: []
ordinal: 4000
workflow_history:
  - at: '2026-12-31T17:21:06Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`resumesux_domain` is a git dependency with no `ref:` pin — builds are not
reproducible from `pubspec.lock` alone, and `pub publish` warns on the source.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 pubspec.yaml pins resumesux_domain with a ref: (commit SHA) and dart pub get resolves ref == resolved-ref
- [x] #2 Repo gate green: dart analyze --fatal-infos --fatal-warnings, dart test, dart format check on lib test bin
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Pinned the resumesux_domain git dependency to commit SHA 02ddf1549d6c90b0fc73991c4fad3e0d4f8f9084 in both pubspec.yaml files of this repo (root and the nested resumesux_tui package; both carried the same url-only git block). pubspec.lock is gitignored and was untracked, so the ref: is the only reproducible record: a fresh clone now resolves the same domain tree instead of the domain repo default-branch HEAD. dart pub get on both packages logs resumesux_domain 1.0.0 from git ... at 02ddf1 and the lock records ref == resolved-ref == the pin. Domain main was 02ddf15 (the prior lock sat at 0a56cf1, two doc-comment commits behind); the 0a56cf1..02ddf15 diff is doc comments, analysis_options, .gitattributes and tooling only — no API change. The publish warning against the git source itself remains (dart pub publish --dry-run still lists the git-source and plural docs/ warnings, unchanged on a clean tree); that half of the item only clears by publishing the domain package to a hosted registry, and it is recorded in CHANGELOG.md.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes1-job-card-t_cf8cbd27
created: 2026-12-31T17:21:05Z

---

2026-12-31 (job card-t_cf8cbd27): pubspec.yaml (root + resumesux_tui) now pin resumesux_domain to ref 02ddf1549d6c90b0fc73991c4fad3e0d4f8f9084; code commit a69d5b8. dart pub get resolves the pin (lock ref == resolved-ref == 02ddf1549d6c90b0fc73991c4fad3e0d4f8f9084). Gate: dart analyze --fatal-infos --fatal-warnings -> No issues found!; dart test -> 30 passed; dart format --output=none --set-exit-if-changed lib test bin -> 0 changed. dart pub publish --dry-run: git-source warning remains (private domain package, publish_to: none) — unchanged by a ref:.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
resumesux_domain is pinned by ref: 02ddf1549d6c90b0fc73991c4fad3e0d4f8f9084 in both pubspec.yaml files; pub get resolves ref == resolved-ref. Gate green: analyze clean, 30 tests pass, format 0 changed. The pub publish git-source warning is inherent to a private git dependency and stays (tracked in CHANGELOG).
<!-- SECTION:FINAL_SUMMARY:END -->
