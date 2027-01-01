# Deviations

Deliberate divergences between this repo and the
[Dart/Flutter Bible](https://github.com/taybiz/dart-flutter-bible) — places where the
code and the doctrine disagree and **this repo must live with it** (bible §1.3).

This file is the record. `AGENTS.md` points here and does not repeat anything from here
(§1.3 D.R.Y.). A divergence that is a **fixable defect** — the code is clearly in the
wrong — is never an entry here; it is a terse item on the repo's queue to go and fix.

Each entry names **the rule and the divergence**, and says why it stands, so a later
agent stops fighting it.

## 1. Error style — the unrun `TaskEither` at the seam, not `Future<Either<...>>` (§4.6, §4.9)

**The rule.** Bible §4.6 makes `Future<Either<Failure, T>>` the default public seam —
repository contract methods and use-case `call()` signatures are `Future<Either<...>>`,
never `TaskEither<...>`, and the implementation terminates its own chain with `.run()`.
Bible §4.9 permits a package to hand the consumer the unrun `TaskEither` instead — not a
violation *provided it declares it* — and §10.20 requires that declaration in the barrel
doc comment, the README, and, on any deviation from the default, this file.

**The divergence.** Every repository contract and every use case in `lib/src/` presents
the unrun `TaskEither<Failure, T>`; the consumers (`bin/resumesux.dart`, the TUI) call
`.run()` (or `fold`) at their own boundary. No repository method or use case returns
`Future<Either<...>>`. The two non-async services are outside the seam: `HandleGenerator`
mints handles synchronously, and `DatabaseService` is the raw document-store port whose
`Future` methods are wrapped by the repository implementations. Nothing throws across a
use-case boundary; failures are `Failure` values.

**Why it stands.** The package is a pure-Dart application layer whose consumers are the
estate's own CLI/TUI entrypoints, which compose the chains before running them; the seam
is declared in the same words in `lib/resumesux_application.dart`, the README, and
`AGENTS.md`, so a consumer is never left to discover it. Handing back a `Future<Either>`
would change every public signature and every call site for no behavior gain.

*Revisit trigger:* a consumer that only ever `fold`s the result, or a third-party
published consumer — terminating the chain inside the implementation would become the
cheaper seam. That is a breaking API change and starts with a queue item, not a drive-by
rewrite.

## 2. Repository contracts live in the application package, not the domain package (§5.1, §3.1)

**The rule.** Bible §5.1 makes the domain package the home of the repository contract:
"`thing_domain` defines `IAccountRepository` and `IAccountDatasource` … The domain package owns
the *contract*; it owns no implementation." The §3.1/§3.2 topologies list repository &
datasource contracts in `thing_domain` beside the entities and failures.

**The divergence.** Measured on the tree, every repository contract lives in this application
package under `lib/src/repositories/` — `BasicCrudContract`, `Transaction`, `UnitOfWork`,
`FileRepository`, `ConfigRepository`, the five business repositories (`Applicant`, `Application`,
`Asset`, `Gig`, `JobReq`) and the four document repositories (`Document`, `CoverLetter`,
`Feedback`, `Resume`) — and the service ports live under `lib/src/services/` (`AiService`,
`AiServiceFactory`, `DatabaseService`, `HandleGenerator`). The sibling `resumesux_domain`
package (pinned git dependency) holds entities, value objects, handles, enums, document types,
AI config types and `Config` only: it declares no `Failure` types and its `AGENTS.md` states
that error handling lives in the application layer. The contracts return
`TaskEither<Failure, T>` over this package's sealed `Failure` hierarchy (`lib/src/failure.dart`),
so their return type is application-layer too.

**Why it stands.** The split is declared on both sides — `AGENTS.md` here states "Domain inner →
application outer", and `resumesux_domain`'s declares a pure-data package with no error
handling, consumed as a pinned git dependency. Moving the contracts into the domain repo would
drag the `Failure` hierarchy and the `Transaction`/`UnitOfWork` seam across a repo boundary,
contradict the domain's declared no-error-types shape, and bump the pin and every consumer for a
package-layout rule with no behavior gain. What the boundary gate
(`test/architecture_test.dart`) pins is the direction that matters: `repositories/` and
`services/` never depend on `usecases/`, production code is cycle-free, and no `src/` library
re-enters through the barrel.

*Revisit trigger:* a split of this package (contracts and usecases separated) or the domain
package starting to carry failures would make the domain the cheaper home for the contracts;
that is a breaking API change across two repos and starts with a queue item, not a drive-by
move.

## 3. The generic `BasicCrudContract<T, TH, TWH>` base takes entity and bare-handle params, and carries `deleteAll` (§4.4, §10.10, §1.5, §5.5, §10.13)

**The rule.** Bible §4.4 and §10.10 make **discrete business params, never cargo/container
objects**, the rule for a business operation's signature (the compact's PARAMS line carries the
same wording to repository methods), and §1.5 makes a handle in business code qualified by its
entity (`applicantHandle`, `jobReqHandle`) — never bare `handle`. §5.5/§10.13 keep repository
contracts transaction-free and wipe-free: no `uow` parameter, no `clearAll`; the transaction
seam sits on the operation (`UnitOfWork`) and a wipe is owned by the operation that performs it.

**The divergence.** `lib/src/repositories/basic_crud_contract.dart` declares one generic
three-parameter CRUD base (`BasicCrudContract<T, TH, TWH>`) that five contracts implement —
`ApplicantRepository`, `ApplicationRepository`, `AssetRepository`, `GigRepository`,
`JobReqRepository`. Its `create`/`update` take the whole entity (`{required T item}` /
`{required TWH item}`), its `getByHandle`/`deleteByHandle` take a bare generic `handle`
(`{required TH handle}`), and it declares a contract-level `deleteAll()` wipe. The
`Transaction? txn` parameter it used to carry is gone (RSUX-18): the contract itself is now
transaction-free.

**Why it stands.** The param is a cohesive domain aggregate, not an anonymous container —
§4.4's own qualifier sends a parameter list that outgrows ~4–5 business inputs to a domain
entity (`Applicant` alone declares 10 fields) — and one generic base serves five repositories
without five copies of the same six signatures, its type arguments keeping each entity and
handle statically checked. The bare `handle` is what lets one base satisfy all five;
entity-qualified handles arrive with a per-entity contract redeclaration the open
use-case parameter items (RSUX-28, RSUX-29) may bring, not as a drive-by (RSUX-24 closed
the positional use-case handle params without touching the contracts). `deleteAll()` has no use
case caller and no implementation in this package.

*Revisit trigger:* redeclaring the five repository contracts with entity-qualified handles and
discrete creation params (or the item that does it) makes the generic base and its `deleteAll`
redundant and retires this entry.

## 4. A hand-rolled document-store port (`DatabaseService`), not a drift/sembast store (§5.3, §5.4, §5.2)

**The rule.** Bible §5.3 makes `drift` the ORM for any sqlite3 persistence, §5.4 makes `sembast`
the default pure-Dart embedded file store for a NoSQL document shape, and §5.2 gives every
repository contract a real persistence adapter, a second in-memory adapter and a shared contract
suite (a package that publishes no adapter is outside that rule, §3.6).

**The divergence.** `lib/src/services/database_service.dart` declares a hand-rolled,
driver-neutral document-store port — `DatabaseService`: six methods (`initialize`, `put`, `get`,
`find`, `drop`, `delete`) over `Map<String, dynamic>` documents keyed by `storeName` / `key`, each
taking an opaque `Object? transaction` handle (typed from `dynamic` in RSUX-17). No implementation
exists in this package: the only references are the abstract declaration and the barrel export, with
no call site in `lib/`, `bin/`, `test/` or `resumesux_tui`, and neither `drift`, `sembast` nor
`sqlite3` appears in `pubspec.yaml` or the committed `pubspec.lock`.

**Why it stands.** This is a contracts-only pure-Dart application-layer package — it ships
contracts and the implementation belongs to the consumer (§3.6) — so no store is hand-rolled here
to substitute for sembast or drift. The port is the seam a consumer's adapter implements (its doc
comment names Sembast, Hive and SQLite as swappable implementations); the store choice of
§5.3/§5.4 binds whichever adapter is written, not this contract. *Rejected:* a `sembast`/`drift`
dependency in this package — a store in the application ring with no data to hold; deleting the
port — a consumer-facing contract removal, not a defect fix. *Revisit trigger:* a concrete
persistence adapter landing in this repo (adopt drift for sqlite-shaped data or sembast for the
document shape, plus an in-memory adapter and a shared contract suite per §5.2), or a consumer
needing queries or partial updates across records.

## 5. `GenerateApplicationUseCase` reports step progress through a `void Function(String)` callback (§1.1, §8.2, §4.4)

**The rule.** Bible §1.1 places the application/use-case ring in the bulls-eye as pure
orchestration — no I/O, no Flutter, no exceptions — with flow one way (UI → use case →
repository → datasource); §8.2 has the state layer wrap use cases and expose derived state
(loading / data / failure); §4.4 makes `call()` take discrete business params. The bible has no
rule for step-level progress reporting from a multi-stage use case, and its one-way flow names no
channel for the core to push progress back to the caller.

**The divergence.** `lib/src/usecases/generate_application_usecase.dart` is the one use case that
takes `required void Function(String) progress` on `call()` and invokes it at each stage (starting,
resume generated, cover letter generated, feedback generated, application generated). The callback
is a plain Dart function type: the use case itself imports no Flutter and performs no I/O — the
effect body belongs to the caller's ring — and the return seam
(`TaskEither<Failure, Application>`) carries only the final outcome, so there is no other channel
for per-step progress. Zero call sites exist today in `lib/`, `bin/`, `test/` or `resumesux_tui`
(the TUI's adapter ring is not wired to this use case).

**Why it stands.** The doctrine is silent on progress reporting, and the state layer's derived
loading/data/failure around a single call cannot express which step of a multi-stage generation is
running; the callback is how this pure-Dart application package lets a CLI/TUI composition root
render step progress without the core knowing about any presentation type. The callback calls'
placement inside the lazy `.map`/`.flatMap` chain was a separate queued defect (RSUX-32);
those calls now sit in `flatMap` effect steps, never inside a `.map()` callback, and are not
part of this accepted divergence.

*Revisit trigger:* the TUI adapter ring (`docs/tui-design-spec.md` §6.2) binding a long-running
generation to this use case and adopting its `Stream<TuiProgress>` state-stream seam — replace
the callback parameter with that stream (or a returned state object) and retire this entry.
