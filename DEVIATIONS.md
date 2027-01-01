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
entity-qualified handles arrive with the per-entity contract redeclaration the use-case
parameter items (RSUX-24, RSUX-28, RSUX-29) own, not as a drive-by. `deleteAll()` has no use
case caller and no implementation in this package.

*Revisit trigger:* redeclaring the five repository contracts with entity-qualified handles and
discrete creation params (or the item that does it) makes the generic base and its `deleteAll`
redundant and retires this entry.
