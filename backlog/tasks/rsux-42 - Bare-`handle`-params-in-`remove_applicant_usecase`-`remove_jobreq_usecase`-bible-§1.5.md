---
id: RSUX-42
title: >-
  Bare `handle` params in `remove_applicant_usecase` / `remove_jobreq_usecase`
  (bible §1.5)
status: To Do
assignee: []
created_date: '2027-01-01T05:44:37Z'
labels:
  - deviation
dependencies: []
ordinal: 42000
workflow_history:
  - at: '2027-01-01T05:44:38Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
RemoveApplicantUsecase.call({required String handle}) and RemoveJobReqUsecase.call({required String handle}) still take an unqualified `handle` in a use-case signature; §1.5 requires business code to qualify the handle by its entity (`applicantHandle`, `jobReqHandle`). They are named params, so outside RSUX-24 (positional use-case params, now closed). Repository contracts keep the bare generic `handle` per DEVIATIONS.md entry 3.
<!-- SECTION:DESCRIPTION:END -->
