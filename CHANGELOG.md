# Changelog

All notable changes to `resumesux_application` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Decisions

- `GenerateApplicationUseCase` reports step progress through a `void Function(String) progress`
  callback threaded through the core, recorded as a stated and accepted deviation in
  `DEVIATIONS.md` entry 5 (bible §1.1, §8.2, §4.4). The bible is silent on progress reporting;
  the callback is a plain Dart function type (the use case imports no Flutter and does no I/O),
  it is the only channel for per-step progress beside the final `TaskEither` outcome, and it has
  zero call sites today. The callback calls' placement inside `.map()` stays a separate queued
  defect (RSUX-32). Revisit when the TUI adapter ring adopts `Stream<TuiProgress>`.
- `lib/src/services/database_service.dart`'s `DatabaseService` — a hand-rolled,
  driver-neutral document-store port (six methods over `Map<String, dynamic>`
  documents keyed by `storeName`/`key` with an opaque `Object? transaction`
  handle) rather than a drift or sembast store — is recorded as a stated and
  accepted deviation in `DEVIATIONS.md` entry 4 (bible §5.3, §5.4, §5.2). This
  is a contracts-only pure-Dart application package: no implementation or call
  site exists (only the abstract declaration and the barrel export; no
  `drift`/`sembast`/`sqlite3` dependency), so the port is the seam a consumer's
  adapter implements and the store rule binds that adapter, not this contract.
  The item's `dynamic transaction` clause was already closed in RSUX-17
  (`Object?` on all five transaction-taking methods). No code changed (RSUX-20).
- The generic `BasicCrudContract<T, TH, TWH>` base keeps whole-entity
  `create`/`update` params, a bare generic `handle`, and a contract-level
  `deleteAll()`, recorded as a stated and accepted deviation in
  `DEVIATIONS.md` entry 3 (bible §4.4, §10.10, §1.5, §5.5, §10.13). The entity
  is a cohesive aggregate (`Applicant` alone declares 10 fields) and one base
  serves five repository contracts; redeclaring them with entity-qualified
  handles and discrete params belongs to the use-case parameter items
  (RSUX-24, RSUX-28, RSUX-29). The `Transaction? txn` parameter is gone, so
  the contract is transaction-free (RSUX-18).
- Repository contracts stay in the application package rather than the domain
  package (`resumesux_domain`), recorded as a stated and accepted deviation in
  `DEVIATIONS.md` entry 2 (bible §5.1, §3.1). The domain package declares itself
  pure data with no `Failure` types and every contract returns
  `TaskEither<Failure, T>` over this package's sealed `Failure` hierarchy, so
  moving the contracts would drag the failure family and the
  `Transaction`/`UnitOfWork` seam across a repo boundary and bump the pinned git
  dependency for a layout rule with no behavior gain; the `dart_arch_test`
  boundary gate already pins the layer direction that matters. No code changed
  (RSUX-15).

### Added

- `test/fixtures/` — the digest / jobreq / output sample data, moved here from the
  Obsidian vault (`Projects/Work/ResumesUX/TestAssets/`) so the fixtures live with the
  code that reads them. Synthetic test data only; the real career corpus stays in the vault.
  `test/fixtures/README.md` documents the shapes. Also noted in `README.md` → Testing.
- `BACKLOG.md` — the repo's open/pending backlog. First entry set covers the
  Windows-lane build and analysis audit and every divergence from the
  `staylorx/dart-flutter-bible` doctrine found during it.
- `CHANGELOG.md` — this file, following Keep a Changelog.

### Changed

- Top-level `docs/` renamed to `doc/` (`git mv`), clearing the last packaging warning of its
  class: `dart pub publish --dry-run` now reports a single remaining warning (the first-party
  `resumesux_domain` git-source dependency, RSUX-4) and no longer says to rename the top-level
  "docs" directory to "doc". Pointers to the repo's own docs updated:
  `doc/tui-design-spec.md` sibling link to `doc/tui-gap-analysis.md`, `resumesux_tui/README.md`
  link to `doc/tui-design-spec.md`, and `DEVIATIONS.md` entry 5 revisit trigger. External-bible
  `docs/` mentions (`AGENTS.md`, `test/dependency_license_test.dart`) left untouched (RSUX-39).
- The repo is now a native pub workspace: the root `pubspec.yaml` declares
  `workspace: [resumesux_tui]` and `resumesux_tui/pubspec.yaml` declares
  `resolution: workspace`, so both packages resolve from one lockfile and one
  `dart pub get` (bible §2 Toolchain, §3.1 Topology A). The root `melos:`
  scripts now fan out per package (`exec.command` for `analyze`, `test` with
  `dirExists: test`, and `clean:deep`), and the nested TUI's duplicate
  `melos:` block and `melos` dev dependency are removed — the root block is
  the single script contract. Side effect: bare `dart analyze` at the repo
  root exits 0 instead of scanning the nested `resumesux_tui` package with
  unresolved imports (RSUX-37's 541 issues), because the workspace resolves
  both packages together. Remaining "single flat package" clauses (contracts
  + use cases + failures in one application package, no adapter package) stay
  as recorded in `DEVIATIONS.md` entries 2 and 4. Fixable toolchain defect
  per bible §1.3/§10.15a, so no new deviation entry. Gate:
  `dart run melos run analyze` -> both packages No issues found!;
  `dart run melos run test` -> 96 root + 67 TUI passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 75
  files, 0 changed (RSUX-35).
- SDK floor raised to the current bible baseline: `pubspec.yaml` and
  `resumesux_tui/pubspec.yaml` now declare `sdk: ">=3.12.0 <4.0.0"` (was
  `>=3.11.0 <4.0.0`) (RSUX-8). The item quoted the bible's old `>=3.10.0`
  floor; the current doctrine (§2 Toolchain) sets the baseline at
  `>=3.12.0 <4.0.0` and makes an SDK constraint a **floor, never a pin** — a
  raised floor is not a deviation (§1.3, §10.15a), and lowering one to match a
  doc is forbidden, so the fix is to align to today's baseline rather than drop
  to 3.10. Both packages resolve and gate green on Dart 3.13.1: root
  `dart analyze --fatal-infos --fatal-warnings` clean, `dart test` 30 passed,
  format 0 changed on `lib test bin`; `resumesux_tui` analyze clean, `dart test`
  67 passed (its 19-file format drift is the pre-existing RSUX-38).
- `README.md` → Testing now describes the suite that actually runs — the
  architecture boundary gate, config repository implementation, HTTP AI service,
  fitness/grade scorers and dependency-licence gate — instead of claiming
  use-case and repository-contract tests that do not exist (RSUX-2). `dart test`
  reports 30 passing tests across the six `test/*.dart` files.
- **The work list moved to a Backlog.md board (`backlog/`, ids `RSUX-<n>`).**
  The root `BACKLOG.md` is deleted, not stubbed: its 35 open items were carried
  over verbatim — 7 build/analysis findings and 28 tasks labelled `deviation` —
  and the deviations-section context became `backlog/docs/deviations/doc-1`.
  Docs that named the old file now point at the board. Open/pending work lives
  on the board; settled decisions and shipped changes live in this file. There
  is no root `BACKLOG.md` and none should be created.
- `lib/src/usecases/get_job_req_usecase.dart` — reformatted with
  `dart format` (the file was the only one in `lib/` failing
  `dart format --output=none --set-exit-if-changed`).

### Fixed

- `resumesux_tui/analysis_options.yaml` — sets `strict-casts`, `strict-inference`
  and `strict-raw-types` true and drops the `strict_top_level_inference: false`
  lint override, matching the root package's bible analyzer gate (RSUX-9). The
  strict block flagged 90 diagnostics (14 errors, 36
  `inference_failure_on_untyped_parameter` warnings, 40
  `strict_top_level_inference` infos) on the untyped private helpers of
  `resumesux_tui/lib/src/widgets/table.dart` and `detail.dart`; every helper
  parameter is now explicitly typed, no behavior changed. Fixable defect per
  bible §1.3/§10.15a, so no `DEVIATIONS.md` entry. Gate: `dart run melos run
  analyze` -> SUCCESS; `dart run melos run test` -> 97 application + 67 tui
  passed; `dart format --output=none --set-exit-if-changed .` -> 0 changed
  (RSUX-43).
- `lib/src/usecases/` — the two remove use cases no longer take a bare `handle`
  (bible §1.5 entity-qualified handles): `RemoveApplicantUseCase.call` now takes
  `{required String applicantHandle}` and `RemoveJobReqUseCase.call`
  `{required String jobReqHandle}`, each forwarding it to the repository
  contract's generic `deleteByHandle(handle:)` (DEVIATIONS.md entry 3 keeps the
  generic base untouched). No call sites existed in the repo or `resumesux_tui`.
  Added `test/handle_param_naming_test.dart`, which scans `lib/src/usecases/`
  for a bare `String handle` / `String id` parameter (red on the old signature,
  verified by revert probe). Fixable defect per bible §1.3/§10.15a, so no
  `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` -> No issues found!;
  `dart run melos run test` -> resumesux_application 97 passed, resumesux_tui
  67 passed; `dart format --output=none --set-exit-if-changed lib test bin` ->
  76 files, 0 changed (RSUX-42).
- `resumesux_tui/analysis_options.yaml` now carries the analyzer gate the root package has:
  `todo: error` plus the `public_member_api_docs` lint. The 365 public members that lint then
  flagged across `resumesux_tui/lib/src/` (`store`, `theme`, `key_model`, `terminal`, `mouse`,
  `screen_buffer`, `ansi`, the widgets, `shell`, `demo_data`) were documented with `///` doc
  comments, and the single-line enums (`LoadState`, `Sorting`, `PaneFocus`, `FocusMode`,
  `StatusLevel`, `MouseButton`) were expanded so each value carries its own doc. A throwaway
  probe confirmed both rules bite under the nested gate (`// TODO:` -> `error ... - todo`,
  an undocumented public member -> `info ... - public_member_api_docs`, rc=2); probe deleted.
  Fixable defect per bible §1.3/§10.15a, so no new `DEVIATIONS.md` entry. Gate:
  `cd resumesux_tui && dart analyze --fatal-infos --fatal-warnings` -> No issues found!
  (365 `public_member_api_docs` infos before); root `dart analyze --fatal-infos
  --fatal-warnings` -> No issues found!; `dart test` -> 96 root + 67 TUI passed;
  `dart format --output=none --set-exit-if-changed .` -> 0 changed. The nested package's
  `strict-casts` / `strict-inference` / `strict-raw-types` stay off and are filed as RSUX-43
  (50 strict diagnostics, 14 of them errors, measured with the three flags on) (RSUX-40).
- Repo is `dart format` clean: reformatted the one root file `tool/clean_deep.dart` and the 22
  of 30 `resumesux_tui/` Dart files that failed `dart format --output=none
  --set-exit-if-changed`. Three single-line `if (...) return ...;` sites in `resumesux_tui/`
  (`lib/src/app/store.dart`, `test/resize_test.dart`, `tool/smoke_test.dart`) gained braces so
  the tall-style formatter's wrap no longer trips `curly_braces_in_flow_control_structures` —
  behaviour unchanged. Gate: `dart format --output=none --set-exit-if-changed lib test bin tool`
  -> 79 files, 0 changed; `dart format --output=none --set-exit-if-changed resumesux_tui` -> 30
  files, 0 changed; `dart run melos run analyze` -> both packages No issues found!;
  `dart run melos run test` -> 96 root + 67 TUI passed (RSUX-38).
- Two `lib/` comments that cited the retired `BACKLOG.md` now point at the `backlog/` board:
  `lib/src/repositories/business/job_req_repository.dart` (`createJobReqFromContent`, the
  file-system-path coupling note) and `lib/src/services/database_service.dart` (`DatabaseService`,
  the note about moving the port out of the application layer). Comment-only change, no behaviour
  change (RSUX-36).
- `lib/src/usecases/get_job_req_usecase.dart` — `GetJobReqUseCase.call()` no longer discards the
  `JobReqWithHandle` returned by its parsing-failure fallback (`ExtractJobReqFromFileUseCase`) and
  re-reads the file to call `createJobReqFromContent` a second time. The fallback's value is
  returned directly: this use case reads the file once, asks the repository to create the job
  requirement once, and returns the extractor's `JobReqWithHandle`. Added
  `test/get_job_req_usecase_test.dart` (5 tests: a parse success returns the parsed
  `JobReqWithHandle` with the extractor untouched, a `ParsingFailure` returns the extractor's
  value with one `readFile` and one `createJobReqFromContent` call, a non-parsing failure
  propagates as `Left` with the extractor untouched, a read failure propagates with nothing else
  run, and composing `call()` leaves the repository untouched until `run()`). Fixable defect per
  bible §1.3/§10.15a, so no new `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` -> No
  issues found!; `dart run melos run test` -> 96 passed; `dart format --output=none
  --set-exit-if-changed lib test bin` -> 75 files, 0 changed (RSUX-33).
- The AI-generation use cases — `GenerateResumeUseCase`, `GenerateCoverLetterUseCase`,
  `GenerateFeedbackUseCase` and `GenerateApplicationUseCase` — now run their side effects inside
  `flatMap` effect steps instead of `.map()` callbacks: the three document generators' optional
  `setLastAiResponse` repository writes, and `GenerateApplicationUseCase`'s `progress` calls, which
  were wrapped in `.map((_) => progress(...))` / `.map((content) { ...; return content; })`.
  `.map` is for pure value transforms; lazy chain behaviour is unchanged (nothing runs until
  `.run()`). Added `test/generate_document_usecases_test.dart` (7 tests: Right returns the document
  and records the last AI response, Left propagates with the repository untouched, `call()` composes
  without touching the repository until `run()`), and `test/generate_application_usecase_test.dart`
  now asserts the exact ordered progress sequence and that no progress fires before `run()`.
  `DEVIATIONS.md` entry 5 no longer lists the placement as a queued defect; the progress callback
  itself stands as the accepted deviation. Fixable defect per bible §1.3/§10.15a, so no new
  `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` -> No issues found!;
  `dart run melos run test` -> 91 passed; `dart format --output=none --set-exit-if-changed
  lib test bin` -> 74 files, 0 changed (RSUX-32).
- `lib/src/usecases/generate_application_usecase.dart` — `GenerateApplicationUseCase.call()` no
  longer derives its saved AI-response key from `jobReq.hashCode.toString()`; it takes the
  job requirement's business handle as `required String jobReqHandle` (bible §1.5: an id is the
  business layer's entity-qualified handle; an `equatable.hashCode` is a VM int, not
  run/platform-stable, and collides) and passes it as `jobReqId` to all six
  `Save*AiResponseUseCase` calls. Zero call sites existed in `lib/`, `bin/`, `test/` or
  `resumesux_tui`. Added `test/generate_application_usecase_test.dart` (3 tests: handle reaches
  all six saves + Right application, cover/feedback skipped when disabled, resume `Left`
  propagates with no save). Fixable defect per bible §1.3/§10.15a, so no `DEVIATIONS.md` entry
  for this clause; the item's progress-callback clause is entry 5. Gate:
  `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 83 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 73 files, 0 changed
  (RSUX-31).
- The six `lib/src/usecases/save_*_ai_response_usecase.dart` use cases —
  `SaveAssetAiResponseUseCase`, `SaveCoverLetterAiResponseUseCase`,
  `SaveFeedbackAiResponseUseCase`, `SaveGigAiResponseUseCase`,
  `SaveJobReqAiResponseUseCase`, `SaveResumeAiResponseUseCase` — no longer wrap
  the repository `saveAiResponse` `TaskEither` in
  `.orElse((_) => TaskEither.right(unit))`, which discarded a typed `Failure`
  and reported success to the caller. Each now returns the repository
  `TaskEither` directly, so a save failure travels as a `Left` value per the
  declared functional error style (AGENTS.md, bible §4.6/§4.9); the
  no-response and null-repository branches still answer `Right(unit)` as a
  no-op. Added `test/save_ai_response_usecases_test.dart` (21 tests). Fixable
  defect per bible §1.3/§10.15a, so no `DEVIATIONS.md` entry. Gate:
  `dart run melos run analyze` -> No issues found!; `dart run melos run test`
  -> 80 passed; `dart format --output=none --set-exit-if-changed lib test bin`
  -> 72 files, 0 changed (RSUX-30).
- `lib/src/usecases/update_applicant_usecase.dart` and
  `lib/src/usecases/update_job_req_usecase.dart` — the two update use cases no
  longer take a whole handle-wrapped entity on `call()` (bible §4.4: `call()`
  takes discrete business params, never a container object; §1.5: handle
  qualified by its entity). `UpdateApplicantUseCase.call` now takes
  `{required String applicantHandle, required Applicant applicant}` and
  `UpdateJobReqUseCase.call` takes `{required String jobReqHandle, required
  JobReq jobReq}`, each building the `ApplicantWithHandle` / `JobReqWithHandle`
  wrapper internally for the repository contract (whose generic whole-entity
  `update` stays under `DEVIATIONS.md` entry 3). Zero call sites existed
  anywhere (`lib/`, `bin/`, `test/`, `resumesux_tui/`). Added
  `test/update_usecases_test.dart` (4 tests). Fixable defect per bible
  §1.3/§10.15a, so no new `DEVIATIONS.md` entry. Gate: `dart run melos run
  analyze` -> No issues found!; `dart run melos run test` -> 59 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 71 files,
  0 changed (RSUX-29).
- `lib/src/usecases/create_application_usecase.dart` and
  `lib/src/usecases/create_jobreq_usecase.dart` — the two create use cases no
  longer take domain cargo at construction (bible §4.4: construction takes
  dependencies, `call()` takes the business inputs). Both constructors now take
  only `{required repository, required handleGenerator}`;
  `CreateApplicationUseCase.call` takes `{required Applicant applicant,
  required JobReq jobReq, required Resume resume, CoverLetter? coverLetter,
  Feedback? feedback}` and drops its unused required `outputDir` parameter, and
  `CreateJobReqUseCase` drops its five unused constructor fields (`applicant`,
  `jobReq`, `resume`, `coverLetter`, `feedback` — never read, it builds its own
  `JobReq` from `title`/`content`). Zero call sites existed anywhere
  (`lib/`, `bin/`, `test/`, `resumesux_tui/`), and neither class was in the
  barrel before or after (barrel unchanged). Added
  `test/create_usecases_test.dart` (4 tests). Fixable defect per bible
  §1.3/§10.15a, so no `DEVIATIONS.md` entry. Gate: `dart run melos run analyze`
  -> No issues found!; `dart run melos run test` -> 55 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 70 files,
  0 changed (RSUX-28).
- `lib/src/usecases/` and `test/` — standardized the use-case suffix on
  `UseCase` across the package (bible §1.4/§2: every use case is
  `*UseCase`). Renamed the 22 classes spelled `*Usecase` (`GetApplicantUseCase`,
  `GetJobReqUseCase`, `GenerateApplicationUseCase`, `GenerateCoverLetterUseCase`,
  `GenerateFeedbackUseCase`, `GenerateResumeUseCase`, `GetAllApplicantsUseCase`,
  `GetConfigUseCase`, `GetDefaultProviderUseCase`, `RemoveApplicantUseCase`,
  `RemoveJobReqUseCase`, `SaveAssetAiResponseUseCase`,
  `SaveCoverLetterAiResponseUseCase`, `SaveFeedbackAiResponseUseCase`,
  `SaveGigAiResponseUseCase`, `SaveJobReqAiResponseUseCase`,
  `SaveResumeAiResponseUseCase`, `UpdateApplicantUseCase`, `UpdateJobReqUseCase`,
  `ExtractJobReqFromFileUseCase`, `ExtractAssetsFromDigestUseCase`,
  `ExtractGigsFromDigestUseCase`) plus their camelCase constructor fields
  (`generateResumeUseCase`, `createJobReqUseCase`, …) and the test helper locals
  (`gigsUseCase`, `assetsUseCase`, `applicantUseCase`); the four classes already
  spelled `UseCase` (`CreateApplicationUseCase`, `CreateJobReqUseCase`,
  `GetApplicationUseCase`, `ExtractApplicantFromDigestUseCase`) are unchanged.
  Zero call sites outside the package (`bin/` and `resumesux_tui/` reference no
  use case); snake_case file names stay `_usecase.dart`. Added
  `test/naming_test.dart`, a guard that fails if `lib/` spells the suffix
  `Usecase`. Fixable defect per bible §1.3/§10.15a, so no `DEVIATIONS.md`
  entry. Gate: `dart run melos run analyze` -> No issues found!;
  `dart run melos run test` -> 51 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 69 files,
  0 changed (RSUX-27).
- `lib/src/usecases/get_jobreq_usercase.dart` (typo) — deleted: a second, unreachable
  `GetJobReqUsecase` definition, never exported from the barrel nor imported anywhere
  (`lib/`, `bin/`, `test/`, `resumesux_tui/` had zero references), leaving the live
  file-path `GetJobReqUsecase` in `get_job_req_usecase.dart` as the single definition.
  Fixable defect per bible §1.3/§10.15a (dead code), so no `DEVIATIONS.md` entry. Gate:
  `dart run melos run analyze` -> No issues found!; `dart run melos run test` -> 50
  passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 68 files,
  0 changed (RSUX-26).
- `lib/src/usecases/get_application_usecase.dart` — `GetApplicationUseCase`'s entry
  point is now `call()` (was `execute()`), with a doc comment naming
  `[applicationHandle]`, and the file is exported from the barrel
  (`lib/resumesux_application.dart`) instead of being absent from it.
  The class/constructor/method `///` docs the item also flagged already landed in
  `339f9b4` (public-API docs pass), so only the rename, the handle doc and the barrel
  export remained. Fixable defect per bible §1.3/§10.15a (use case entry point is
  `call()`), so no `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` ->
  No issues found!; `dart run melos run test` -> 50 passed; `dart format --output=none
  --set-exit-if-changed lib test bin` -> 69 files, 0 changed (RSUX-25).
- `lib/src/usecases/` — the three get use cases no longer take a single positional
  bare `handle` (bible §2.5 named params, §1.5 entity-qualified handles):
  `GetApplicantUsecase.call` now takes `{required String applicantHandle}`,
  `GetApplicationUseCase.execute` `{required String applicationHandle}` and
  `GetJobReqUsecase.call` (`get_jobreq_usercase.dart`) `{required String jobReqHandle}`.
  No call sites existed in the repo or `resumesux_tui`, and the repository contracts
  keep their generic `{required TH handle}` per `DEVIATIONS.md` entry 3; the two
  remaining named bare-`handle` use cases (`remove_applicant_usecase.dart`,
  `remove_jobreq_usecase.dart`) are filed as RSUX-42. Fixable defect per bible
  §1.3/§10.15a, so no `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` ->
  No issues found!; `dart run melos run test` -> 50 passed; `dart format --output=none
  --set-exit-if-changed lib test bin` -> 69 files, 0 changed (RSUX-24).
- `lib/src/usecases/yaml_digest/` — removed the last `TaskEither.tryCatch`
  calls from use cases (bible §4.5/§4.8). `dart:io` directory traversal and
  file reads (`Directory`, `listSync`, `readAsString`, `Platform.pathSeparator`)
  moved out of `ExtractApplicantFromDigestUseCase`,
  `ExtractAssetsFromDigestUsecase` and `ExtractGigsFromDigestUsecase` behind a
  new `DigestFileReader` service port (`lib/src/services/digest_file_reader.dart`,
  exported from the barrel) returning `TaskEither<Failure, List<DigestMarkdownFile>>`;
  `DigestFileReaderImpl` (`lib/src/infrastructure/digest_file_reader_impl.dart`)
  is the adapter boundary that wraps the throwing file-system calls and
  answers `ServiceFailure` values. The three use cases inject the reader and
  compose with `flatMap` and `TaskEither.traverseListSeq`; extraction behaviour
  is unchanged (a parse/AI failure skips that file, the asset tag still falls
  back to the first path segment under `assets/`, now from the reader's
  `/`-separated `relativePath`). Zero `TaskEither.tryCatch` and zero `dart:io`
  remain in `lib/src/usecases/`. Fixable defect per bible §1.3/§10.15a, so no
  `DEVIATIONS.md` entry. Added `test/digest_file_reader_impl_test.dart` (4
  tests) and `test/yaml_digest_extraction_test.dart` (6 tests). Gate: `dart run
  melos run analyze` -> No issues found!; `dart run melos run test` -> 50
  passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 0
  changed. (RSUX-22, RSUX-23).
- `lib/src/usecases/` — removed every hand-rolled `try`/`catch` and `throw` from
  the four extraction use cases (bible §4.8/§4.5). AI-response JSON decoding
  moved behind a new `JsonResponseParser` service port
  (`lib/src/services/json_response_parser.dart`), implemented at the adapter
  boundary by `JsonResponseParserImpl` (`lib/src/infrastructure/`), which
  converts `dart:convert`'s `FormatException` into a `ParsingFailure` value.
  `ExtractJobReqFromFileUsecase`, `ExtractApplicantFromDigestUseCase`,
  `ExtractAssetsFromDigestUsecase` and `ExtractGigsFromDigestUsecase` take the
  parser as a required dependency. `ExtractJobReqFromFileUsecase` now chains
  `FileRepository.readFile`'s `Either` with `flatMap` instead of throwing the
  failure inside a `TaskEither.tryCatch`, and
  `ExtractApplicantFromDigestUseCase.call` returns a repository failure as a
  `Left` value instead of throwing it. Fixable defect per bible
  §1.3/§10.15a, so no `DEVIATIONS.md` entry. Added
  `test/json_response_parser_impl_test.dart` (3 tests). Gate: `dart run melos
  run analyze` -> No issues found!; `dart run melos run test` -> 40 passed;
  `dart format --output=none --set-exit-if-changed` on the changed files -> 0
  changed (root `tool/clean_deep.dart` drift is the pre-existing RSUX-38)
  (RSUX-21).
- `lib/src/repositories/unit_of_work.dart` — `UnitOfWork` is now a function
  type (`TaskEither<Failure, T> Function<T>({required TaskEither<Failure, T>
  Function() body})`) instead of an abstract class with `run()` plus manual
  `commit()`/`rollback()` over a `Transaction` handle. Bible §5.5 makes the
  transaction seam a body-taking function that answers with the body's own
  result — rollback is a value, not an exception, and the adapter publishes
  the open unit for the duration of the body. The manual methods and the
  handle are gone; the now-unreferenced `lib/src/repositories/transaction.dart`
  (`Transaction`) and its barrel export were deleted. `test/unit_of_work_test.dart`
  pins the function-type shape (a generic function assigns to `UnitOfWork` and
  a `Left` body failure travels as a value). Fixable defect per bible
  §1.3/§10.15a, so no `DEVIATIONS.md` entry (RSUX-19).
- `lib/src/repositories/basic_crud_contract.dart` — `BasicCrudContract` no
  longer takes `Transaction? txn`: the optional parameter was removed from
  `create`, `deleteAll`, `deleteByHandle` and `update` together with the
  now-unused `transaction.dart` import. Bible §5.5/§10.13 keep repository
  contracts transaction-free — the transaction seam sits on the operation
  (`UnitOfWork`), so the item's `IUnitOfWork? uow` alternative is not the
  sanctioned shape either; no `DEVIATIONS.md` entry for this half. No use case
  passed `txn`, so no call site changed. The item's barrel-import clause was
  already fixed in `25b3aad` (direct `src/` imports, enforced by
  `test/architecture_test.dart`); the remaining generic param-shape clause is
  recorded as `DEVIATIONS.md` entry 3. Gate: `dart run melos run analyze` ->
  No issues found!; `dart run melos run test` -> 35 passed; `dart format
  --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed
  (RSUX-18).
- `lib/src/repositories/transaction.dart` and `lib/src/services/database_service.dart`
  — the opaque driver handles are no longer `dynamic`: `Transaction.db` is now
  `Object get db` (doc says opaque, driver-specific handle) and the `transaction`
  parameter on all five `DatabaseService` methods (`put`, `get`, `find`, `drop`,
  `delete`) is `Object?`. The application layer never inspects these handles, so
  the contract keeps static checking and implementers cast to their concrete
  driver type at their own boundary. Measured: `dynamic transaction` occurred 5
  times (one per method) and no `dynamic` remains in either file outside the
  `Map<String, dynamic>` document values; no implementation or call site of
  `Transaction`/`DatabaseService` exists in this package, `resumesux_domain`, or
  `resumesux_tui`. Bible §1.3/§10.15a triage: a fixable type-safety defect, not
  a must-live-with divergence, so no `DEVIATIONS.md` entry. Gate: `dart run
  melos run analyze` -> No issues found!; `dart run melos run test` -> 35
  passed; `dart format --output=none --set-exit-if-changed lib test bin` -> 62
  files, 0 changed (RSUX-17).
- `lib/src/services/transaction.dart` — deleted the dead duplicate
  `abstract class Transaction` (empty body, imported nowhere, never exported
  from the barrel). The live contract is `lib/src/repositories/transaction.dart`
  (barrel-exported; used by `UnitOfWork` and `BasicCrudContract`), so the
  package now declares one `Transaction` type. Bible §1.3/§10.15a triage: a
  fixable defect (dead code), not a must-live-with divergence, so no
  `DEVIATIONS.md` entry. Gate: `dart run melos run analyze` -> No issues
  found!; `dart run melos run test` -> 35 passed; `dart format --output=none
  --set-exit-if-changed lib test bin` -> 62 files, 0 changed (RSUX-16).
- `lib/src/failure.dart` — the failure hierarchy now follows the bible's shape
  (§4.2): `Failure` is the open `abstract base` root carrying `message` and
  value equality (`with Equatable`, `props => [message]`), and the application
  layer's 15 leaves are `final` classes closed under the `sealed`
  `ApplicationFailure` set, so a `switch` over the set is exhaustive. The stale
  doc comment citing the `dartz` package now names `fpdart`. Adds the
  `equatable: ^2.1.0` runtime dependency (MIT, labelled in `pubspec.yaml`;
  ^2.x because `resumesux_domain` constrains `equatable` to `^2.0.7`), and
  `test/failure_test.dart` pins the contract (open root, 15 leaves, exhaustive
  switch, equality by message; a probe leaf trips
  `non_exhaustive_switch_expression`, measured then reverted). The backlog item
  counted 17 failure classes; the file carries 16 (1 root + 15 leaves) (RSUX-14).
  Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues found!;
  `dart test` -> 35 passed; `dart format --output=none --set-exit-if-changed
  lib test bin` -> 63 files, 0 changed.
- `README.md` — removed the `## Architecture` section (it restated doctrine the
  bible owns, D.R.Y.) and the `## Usage` snippet that referenced symbols the
  package does not export (`UuidHandleGenerator()`, `ApplicantRepositoryImpl()`,
  `CreateApplicantUseCase`) — example code belongs in tests or `example/`, not
  README prose (bible §1.6, §2.8). In their place: a `## Getting started` block
  of commands verified on the tree (`dart pub get`, `dart test`,
  `dart run bin/resumesux.dart --help`) plus a pointer to `AGENTS.md` and the
  bible; the `## Dependencies` list now names every runtime dependency in
  `pubspec.yaml` (RSUX-13). Pending human paste: `AGENTS.md` (protected
  instruction file) still says `dart run resumesux --help`, which fails with
  `Could not find package resumesux`; the exact replacement is in the RSUX-13
  card comment. No code changed. Gate: `dart analyze --fatal-infos
  --fatal-warnings` -> No issues found!; `dart test` -> 30 passed; `dart format
  --output=none --set-exit-if-changed lib test bin` -> 62 files, 0 changed.
- `README.md` + `DEVIATIONS.md` — the error style is now declared in every home
  the bible names (RSUX-12; bible §4.9/§10.20). The README carries an
  `## Error style` section near the top quoting the barrel's declaration
  verbatim — FP-style tuples, unrun `TaskEither<Failure, T>`, `.run()` for
  `Future<Either<Failure, T>>` — the barrel doc itself landed in `ac91823`
  (RSUX-11). New `DEVIATIONS.md` entry 1 records the unrun-TaskEither seam as a
  stated and accepted departure from the `Future<Either<...>>` default (§4.6):
  every repository contract and use case presents the unrun `TaskEither`, and
  the CLI/TUI consumers `.run()` at their own boundary. No code changed.
  Pending human paste: `AGENTS.md` (protected instruction file) still needs the
  one-line pointer to `DEVIATIONS.md`; the exact block is in the RSUX-12 card
  comment. Gate: `dart analyze --fatal-infos --fatal-warnings` -> No issues
  found!; `dart test` -> 30 passed; `dart format --output=none
  --set-exit-if-changed lib test bin` -> 62 files, 0 changed.
- `lib/resumesux_application.dart` — the barrel's bare `library;` now carries a
  library doc comment declaring the package's error style (RSUX-11): FP-style
  tuples, every repository, service and use-case call returns
  `TaskEither<Failure, T>`; `.run()` it for `Future<Either<Failure, T>>`
  (bible §4.9/§10.20). The doc also states why the barrel re-exports the whole
  `resumesux_domain` barrel (one import for both layers, the same shape
  `bpmn_application` and `circuit_planner_core` use). No code changed. Gate:
  `dart analyze --fatal-infos --fatal-warnings` -> No issues found!;
  `dart test` -> 30 passed; `dart format --output=none --set-exit-if-changed lib
  test bin` -> 62 files, 0 changed.
- `analysis_options.yaml` — aligned with the bible analyzer gate (RSUX-9). Dropped
  the severity downgrades/overrides (`invalid_assignment: warning`,
  `missing_return: error`, `dead_code: info`), the `prefer_const_constructors:
  ignore` that cancelled the same-named rule enabled under `linter.rules`, the
  obsolete `strong-mode` block and the commented-out `custom_lint` block. The file
  now keeps the `package:lints/recommended.yaml` include — the same base the
  bible's own `example/analysis_options.yaml` uses, so that clause of the item was
  stale — plus the `strict-casts`/`strict-inference`/`strict-raw-types` block,
  `todo: error` and `public_member_api_docs: true`. Removing the ignore surfaced
  two `prefer_const_constructors` infos in
  `lib/src/usecases/extract_jobreq_from_file_usecase.dart`; both fixed with
  `const` (`ValidationFailure`, `ParsingFailure`). Gate: `dart analyze
  --fatal-infos --fatal-warnings` -> No issues found!; `dart test` -> 30 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 62 files,
  0 changed.
- `analysis_options.yaml` — the `public_member_api_docs` / `todo: error` gate the
  item asked for was already in place (RSUX-7). Both mappings arrived in commit
  `339f9b4` ("chore: tighten analysis_options strict block; document public API;
  move stray TODOs to BACKLOG", 2026-10-08) — `todo: error` at
  `analysis_options.yaml:19`, `public_member_api_docs: true` at
  `analysis_options.yaml:44` — after the audit snapshot the retired BACKLOG item
  came from (`d4c1026`, 2026-02-23, where `todo` was commented out and the doc
  lint absent). Verified they bite on `main`: a probe file carrying `// TODO:`
  and an undocumented public function fails the gate with `error - TODO ... -
  todo` and `info - Missing documentation for a public member ... -
  public_member_api_docs` (rc=3; probe deleted). Gate: `dart analyze --fatal-infos
  --fatal-warnings` -> No issues found!; `dart test` -> 30 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed
  (`tool/clean_deep.dart` format drift is the pre-existing RSUX-38). The nested
  `resumesux_tui/` package (added 2026-10-11) has its own `analysis_options.yaml`
  without the two rules — filed as RSUX-40. No code changed in this close.
- `lib/` — no `TODO` comments remain, so the `todo: error` mapping in
  `analysis_options.yaml` no longer fires (RSUX-5). The two comments the item named
  were already rewritten out by commit `339f9b4` ("chore: tighten analysis_options
  strict block; document public API; move stray TODOs to BACKLOG"):
  `lib/src/repositories/business/job_req_repository.dart:24` and
  `lib/src/services/database_service.dart:2` became comments citing BACKLOG.
  Measured on `main`: `git grep -c TODO HEAD -- lib/` -> 0 files; `todo: error`
  still mapped at `analysis_options.yaml:19`; `dart analyze --fatal-infos
  --fatal-warnings` -> No issues found!; `dart test` -> 30 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed.
  No code changed in this close.
- `pubspec.yaml` (root and `resumesux_tui/`) — pinned the `resumesux_domain` git
  dependency to commit SHA `02ddf1549d6c90b0fc73991c4fad3e0d4f8f9084` (RSUX-4).
  `pubspec.lock` is gitignored, so the `ref:` is the only reproducible record: a
  clone now resolves the same domain tree (`ref` and `resolved-ref` both equal the
  pin) instead of whatever the domain repo's default-branch HEAD happens to be.
  `dart pub publish --dry-run` still warns against the git source itself — that
  half of the item's premise only clears if `resumesux_domain` is published to a
  hosted registry, not by a `ref:`. Gate: `dart analyze --fatal-infos
  --fatal-warnings` -> No issues found!; `dart test` -> 30 passed;
  `dart format --output=none --set-exit-if-changed lib test bin` -> 0 changed.
- `pubspec.yaml` — declared `repository: https://github.com/staylorx/resumesux_application`
  (RSUX-3), matching the estate convention (`bpmn_application`,
  `circuit_planner_core`, `id_*`). `dart pub publish --dry-run` no longer warns
  "It's strongly recommended to include a homepage or repository field"; the two
  remaining warnings are the first-party `resumesux_domain` git dependency
  (private package, `publish_to: none`) and the plural `docs/` directory (filed
  as RSUX-39).
- `lib/src/usecases/yaml_digest/extract_applicant_from_digest_usecase.dart` —
  removed the redundant `package:resumesux_domain/resumesux_domain.dart` import
  (everything used was already provided by the package barrel). This was the last
  diagnostic standing between the repo and a clean
  `dart analyze --fatal-infos --fatal-warnings`; analyze now reports
  `No issues found!`.

### Decisions

- **Open build and analysis findings live on the `backlog/` board; settled
  decisions live here.** Problems stay open on the board; anything acted on or
  settled is recorded in this changelog instead.
- **Doctrine divergences are recorded, not fixed.** Every difference from
  `staylorx/dart-flutter-bible` (13 sections, `docs/`) is written up on the
  `backlog/` board as a task labelled `deviation`, because the bible itself may
  be the side that is wrong. None were changed in this pass.
- **Only two code changes were made, both non-semantic:** one `dart format` pass
  over a single mis-formatted file, and the removal of one redundant import.
  No behaviour, API, or type changed.
- **Push target is `main`.** The repository has no release or long-lived branch;
  the audit commit belongs on `main`.
- `pubspec.yaml` is intentionally left at `publish_to: none`; `dart pub publish
  --dry-run` still runs and is used as a packaging check (see the `backlog/`
  board).

### Notes

- Audited on the Windows lane with Dart SDK 3.13.1 at `main` @ `d4c1026`.
- Gate results after the fixes above: `dart pub get` OK,
  `dart analyze --fatal-infos --fatal-warnings` exit 0,
  `dart format --set-exit-if-changed lib` exit 0,
  `dart test` **exit 65** (no `test/` directory — open backlog item),
  `dart pub publish --dry-run` exit 65 with 2 warnings (open backlog items).

## [1.0.0] - 2026-09-24

The current version of the package (`pubspec.yaml`). No changelog was kept before
this date, so the work that produced 1.0.0 is not reconstructed here — this file
starts tracking from the version in the tree at that point.

[Unreleased]: https://github.com/staylorx/resumesux_application/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/staylorx/resumesux_application/releases/tag/v1.0.0
